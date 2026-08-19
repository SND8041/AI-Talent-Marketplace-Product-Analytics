USE ai_talent_marketplace;

-- 1. Candidate funnel
SELECT
    COUNT(*) AS applicants,
    SUM(interviewed) AS interviewed,
    ROUND(100.0 * SUM(interviewed) / COUNT(*), 2) AS interview_rate_percentage
FROM Candidates;

-- 2. Full funnel
SELECT
    COUNT(DISTINCT c.candidate_id) AS applicants,
    COUNT(DISTINCT i.candidate_id) AS interviewed,
    COUNT(DISTINCT m.candidate_id) AS matched,
    COUNT(DISTINCT CASE WHEN m.hired = 1 THEN m.candidate_id END) AS hired
FROM Candidates c
LEFT JOIN Interviews i ON c.candidate_id = i.candidate_id
LEFT JOIN Matches m ON c.candidate_id = m.candidate_id;

-- 3. Applicant-to-hire conversion by experiment group
SELECT
    c.experiment_group,
    COUNT(*) AS applicants,
    COUNT(DISTINCT CASE WHEN m.hired = 1 THEN c.candidate_id END) AS hires,
    ROUND(
        100.0 * COUNT(DISTINCT CASE WHEN m.hired = 1 THEN c.candidate_id END) / COUNT(*),
        2
    ) AS applicant_to_hire_rate_percentage
FROM Candidates c
LEFT JOIN Matches m ON c.candidate_id = m.candidate_id
GROUP BY c.experiment_group;

-- 4. Average time-to-hire by experiment group
SELECT
    c.experiment_group,
    ROUND(AVG(DATEDIFF(m.hire_date, c.applied_at)), 2) AS avg_days_to_hire
FROM Candidates c
JOIN Matches m ON c.candidate_id = m.candidate_id
WHERE m.hired = 1
GROUP BY c.experiment_group;

-- 5. Candidate experience by experiment group
SELECT
    experiment_group,
    ROUND(AVG(candidate_experience_score), 2) AS avg_candidate_experience
FROM CandidateExperience
GROUP BY experiment_group;

-- 6. Candidate source quality
SELECT
    c.source,
    COUNT(*) AS applicants,
    COUNT(DISTINCT CASE WHEN m.hired = 1 THEN c.candidate_id END) AS hires,
    ROUND(
        100.0 * COUNT(DISTINCT CASE WHEN m.hired = 1 THEN c.candidate_id END) / COUNT(*),
        2
    ) AS hire_rate_pct
FROM Candidates c
LEFT JOIN Matches m ON c.candidate_id = m.candidate_id
GROUP BY c.source
ORDER BY hire_rate_pct DESC;

-- 7. Monthly payout summary
SELECT
    DATE_FORMAT(payout_date, '%Y-%m') AS month,
    ROUND(SUM(gross_payout_usd), 2) AS total_payout_usd,
    COUNT(*) AS paid_hires
FROM Payouts
GROUP BY DATE_FORMAT(payout_date, '%Y-%m')
ORDER BY month;

-- 8. Match-score quality
SELECT
    CASE
        WHEN match_score >= 90 THEN '90-100'
        WHEN match_score >= 80 THEN '80-89'
        WHEN match_score >= 70 THEN '70-79'
        ELSE '<70'
    END AS score_band,
    COUNT(*) AS matches,
    SUM(hired) AS hires,
    ROUND(100.0 * SUM(hired) / COUNT(*), 2) AS hire_rate_pct
FROM Matches
GROUP BY score_band
ORDER BY MIN(match_score) DESC;

-- 9. Quick database validation
SELECT 'Candidates' AS table_name, COUNT(*) AS row_count FROM Candidates
UNION ALL
SELECT 'Interviews', COUNT(*) FROM Interviews
UNION ALL
SELECT 'Matches', COUNT(*) FROM Matches
UNION ALL
SELECT 'Payouts', COUNT(*) FROM Payouts
UNION ALL
SELECT 'CandidateExperience', COUNT(*) FROM CandidateExperience;