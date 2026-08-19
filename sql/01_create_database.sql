DROP DATABASE IF EXISTS ai_talent_marketplace;
CREATE DATABASE ai_talent_marketplace;
USE ai_talent_marketplace;

CREATE TABLE Candidates (
    candidate_id INT PRIMARY KEY,
    role VARCHAR(50) NOT NULL,
    source VARCHAR(30) NOT NULL,
    location VARCHAR(30) NOT NULL,
    years_experience DECIMAL(4,1) NOT NULL,
    skill_score DECIMAL(5,1) NOT NULL,
    applied_at DATE NOT NULL,
    experiment_group ENUM('existing_ranking','new_ranking') NOT NULL,
    interviewed TINYINT(1) NOT NULL
);

CREATE TABLE Interviews (
    interview_id INT PRIMARY KEY,
    candidate_id INT NOT NULL,
    interview_score DECIMAL(5,1) NOT NULL,
    interview_date DATE NOT NULL,
    passed_interview TINYINT(1) NOT NULL,
    CONSTRAINT fk_interviews_candidate
        FOREIGN KEY (candidate_id) REFERENCES Candidates(candidate_id)
);

CREATE TABLE Matches (
    match_id INT PRIMARY KEY,
    candidate_id INT NOT NULL,
    interview_id INT NOT NULL,
    match_score DECIMAL(5,1) NOT NULL,
    matched_at DATE NOT NULL,
    hired TINYINT(1) NOT NULL,
    hire_date DATE NULL,
    CONSTRAINT fk_matches_candidate
        FOREIGN KEY (candidate_id) REFERENCES Candidates(candidate_id),
    CONSTRAINT fk_matches_interview
        FOREIGN KEY (interview_id) REFERENCES Interviews(interview_id)
);

CREATE TABLE Payouts (
    payout_id INT PRIMARY KEY,
    candidate_id INT NOT NULL,
    match_id INT NOT NULL,
    gross_payout_usd DECIMAL(10,2) NOT NULL,
    payout_date DATE NOT NULL,
    CONSTRAINT fk_payouts_candidate
        FOREIGN KEY (candidate_id) REFERENCES Candidates(candidate_id),
    CONSTRAINT fk_payouts_match
        FOREIGN KEY (match_id) REFERENCES Matches(match_id)
);

CREATE TABLE CandidateExperience (
    candidate_id INT PRIMARY KEY,
    experiment_group ENUM('existing_ranking','new_ranking') NOT NULL,
    candidate_experience_score DECIMAL(3,1) NOT NULL,
    CONSTRAINT fk_experience_candidate
        FOREIGN KEY (candidate_id) REFERENCES Candidates(candidate_id)
);