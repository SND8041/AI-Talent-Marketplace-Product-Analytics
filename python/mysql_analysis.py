import os
import mysql.connector
import pandas as pd
from scipy.stats import chi2_contingency, ttest_ind
from sklearn.ensemble import GradientBoostingClassifier
from sklearn.metrics import roc_auc_score, classification_report
from sklearn.model_selection import train_test_split

DB_CONFIG = {
    "host": os.getenv("MYSQL_HOST", "localhost"),
    "user": os.getenv("MYSQL_USER", "root"),
    "password": os.getenv("MYSQL_PASSWORD", ""),
    "database": os.getenv("MYSQL_DATABASE", "ai_talent_marketplace"),
}

connection = mysql.connector.connect(**DB_CONFIG)

query = '''
SELECT
    c.candidate_id,
    c.experiment_group,
    c.years_experience,
    c.skill_score,
    c.interviewed,
    i.interview_score,
    m.match_score,
    COALESCE(m.hired, 0) AS hired,
    c.applied_at,
    m.hire_date,
    ce.candidate_experience_score
FROM Candidates c
LEFT JOIN Interviews i
    ON c.candidate_id = i.candidate_id
LEFT JOIN Matches m
    ON c.candidate_id = m.candidate_id
LEFT JOIN CandidateExperience ce
    ON c.candidate_id = ce.candidate_id
'''

df = pd.read_sql(query, connection)
connection.close()

df["applied_at"] = pd.to_datetime(df["applied_at"])
df["hire_date"] = pd.to_datetime(df["hire_date"])
df["time_to_hire_days"] = (df["hire_date"] - df["applied_at"]).dt.days
df["hired"] = df["hired"].astype(int)

print("\n=== DATA CHECK ===")
print(f"Candidates retrieved: {len(df):,}")
print(df["experiment_group"].value_counts())

print("\n=== HIRING CONVERSION BY RANKING METHOD ===")
summary = (
    df.groupby("experiment_group")["hired"]
      .agg(applicants="count", hires="sum", hire_rate="mean")
)
summary["applicant_to_hire_rate_percentage"] = summary["hire_rate"] * 100
print(summary[["applicants", "hires", "applicant_to_hire_rate_percentage"]].round(2))

print("\n=== A/B TEST: HIRING CONVERSION ===")
contingency = pd.crosstab(df["experiment_group"], df["hired"])
chi2, p_value, dof, expected = chi2_contingency(contingency)

rates = df.groupby("experiment_group")["hired"].mean()
existing_rate = rates["existing_ranking"]
new_rate = rates["new_ranking"]

print(f"Existing ranking hire rate: {existing_rate * 100:.2f}%")
print(f"New ranking hire rate:      {new_rate * 100:.2f}%")
print(f"Absolute change:            {(new_rate-existing_rate)*100:.2f} percentage points")
print(f"Relative lift:              {((new_rate-existing_rate)/existing_rate)*100:.2f}%")
print(f"Chi-square p-value:         {p_value:.4f}")

print("\n=== TIME TO HIRE ===")
hired_df = df[df["hired"] == 1]
print(hired_df.groupby("experiment_group")["time_to_hire_days"].agg(["count","mean","median"]).round(2))

existing_tth = hired_df.loc[hired_df["experiment_group"]=="existing_ranking","time_to_hire_days"].dropna()
new_tth = hired_df.loc[hired_df["experiment_group"]=="new_ranking","time_to_hire_days"].dropna()
_, tth_p = ttest_ind(new_tth, existing_tth, equal_var=False)
print(f"Welch t-test p-value: {tth_p:.4f}")

print("\n=== CANDIDATE EXPERIENCE ===")
print(df.groupby("experiment_group")["candidate_experience_score"].agg(["count","mean","median"]).round(3))

existing_exp = df.loc[df["experiment_group"]=="existing_ranking","candidate_experience_score"].dropna()
new_exp = df.loc[df["experiment_group"]=="new_ranking","candidate_experience_score"].dropna()
_, exp_p = ttest_ind(new_exp, existing_exp, equal_var=False)
print(f"Welch t-test p-value: {exp_p:.4f}")

print("\n=== BASELINE HIRING MODEL ===")
model_df = df[df["match_score"].notna()].copy()

features = ["years_experience", "skill_score", "interview_score", "match_score"]
X = model_df[features].fillna(0)
y = model_df["hired"]

X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.25, random_state=42, stratify=y
)

model = GradientBoostingClassifier(random_state=42)
model.fit(X_train, y_train)

probabilities = model.predict_proba(X_test)[:, 1]
predictions = (probabilities >= 0.5).astype(int)

print(f"ROC AUC: {roc_auc_score(y_test, probabilities):.3f}")
print(classification_report(y_test, predictions, digits=3))

importance = pd.Series(model.feature_importances_, index=features).sort_values(ascending=False)
print("Feature importance:")
print(importance.round(4))
