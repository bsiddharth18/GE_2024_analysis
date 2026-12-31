

select * from ge_2024_results  limit 10;
# SUMMARY
SELECT
	*
FROM (
SELECT
	Party,
    COUNT(CASE WHEN Result LIKE '%Won%' THEN 1 END) AS total_seats
FROM ge_2024_results
GROUP BY Party)t
WHERE total_seats >=1
ORDER BY total_seats DESC
;

# 1. Regional political dominance: 
# Which states and constituencies show concentrated support for BJP and Congress? What geographical patterns emerge?
# 2 major politicaSl parties: State-wise seats: BJP vs Congress.
describe ge_2024_results;

SELECT
	*,
    CASE 
		WHEN BJP_seats > INC_seats THEN 'BJP' 
        WHEN INC_seats > BJP_seats THEN 'INC'
        ELSE 'Neutral'
	END AS Majority_party,
    ABS(BJP_seats - INC_seats) AS leading_by
FROM 
(
	SELECT
		State,
		SUM(CASE WHEN Party = 'Bharatiya Janata Party' AND Result LIKE '%Won%' THEN 1 ELSE 0 END) AS BJP_seats,
		SUM(CASE WHEN Party = 'Indian National Congress' AND Result LIKE '%Won%' THEN 1 ELSE 0 END) AS INC_seats
	FROM ge_2024_results
	GROUP BY State )t;



# 2. Vote conversion efficiency:
# How effectively does each party convert its vote share into parliamentary seats?

# % of total seats & % of total vote ie vote share
WITH party_stats AS (
    SELECT
        Party,
        SUM(Total_Votes) AS Party_Votes,

        COUNT(DISTINCT CASE
            WHEN Result LIKE '%Won%'
            THEN CONCAT(State, '|', Constituency)
        END) AS Seats_Won

    FROM ge_2024_results
    GROUP BY Party
),

national_stats AS (
    SELECT
        SUM(Total_Votes) AS Total_Votes,
        COUNT(DISTINCT CONCAT(State, '|', Constituency)) AS Total_Seats
    FROM ge_2024_results
)

SELECT
    p.Party,
    p.Party_Votes,
    ROUND(p.Party_Votes / n.Total_Votes * 100, 2) AS Vote_Share,

    p.Seats_Won,
    ROUND(p.Seats_Won / n.Total_Seats * 100, 2) AS Seat_Share,

    ROUND(
        (p.Seats_Won / n.Total_Seats) /
        (p.Party_Votes / n.Total_Votes), 2
    ) AS Conversion_Efficiency,
    ROUND(
    (p.Seats_Won / n.Total_Seats * 100) -
    (p.Party_Votes / n.Total_Votes * 100), 2
) AS Vote_Seat_Gap

FROM party_stats p
CROSS JOIN national_stats n
ORDER BY Seats_Won DESC, Conversion_Efficiency DESC
LIMIT 10
;


# 3. Electoral competitiveness:
# Where are BJP and Congress facing strong competition, and where do they dominate?

select * from ge_2024_results  limit 10;

WITH ranked_candidates AS (
    SELECT
        State,
        Constituency,
        Party,
        Percentage_of_Votes,

        LEAD(Percentage_of_Votes) OVER(
            PARTITION BY State, Constituency
            ORDER BY Percentage_of_Votes DESC
        ) AS Second_Candidate_Vote_Percentage,

        ROW_NUMBER() OVER(
            PARTITION BY State, Constituency
            ORDER BY Percentage_of_Votes DESC
        ) AS rn

    FROM ge_2024_results
),

winning_margin AS (
    SELECT
        State,
        Constituency,
        Party,
        Percentage_of_Votes AS Winner_Vote_Percentage,
        Second_Candidate_Vote_Percentage,

        ROUND(
            Percentage_of_Votes -
            Second_Candidate_Vote_Percentage, 2
        ) AS Margin

    FROM ranked_candidates
    WHERE rn = 1
)

SELECT *
FROM winning_margin
WHERE Party IN (
    'Bharatiya Janata Party',
    'Indian National Congress'
)
AND Margin < 10
ORDER BY Margin;

# 4. Regional variations: How does each party's electoral performance vary across states? 
# Are there significant differences between their national and regional performance?

select * from ge_2024_results  limit 10;
# CREATE TEMPORARY TABLE state_dominance AS .done
WITH party_state AS (
    SELECT
        State,
        Party,
        COUNT(CASE WHEN Result LIKE '%Won%' THEN 1 END) AS seats,
        SUM(Total_Votes) AS total_votes
    FROM ge_2024_results
    GROUP BY State, Party
),

ranked_parties AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY State
            ORDER BY seats DESC, total_votes DESC
        ) AS rnk
    FROM party_state
),

national_party AS (
    SELECT
        Party,
        SUM(seats) AS national_seats
    FROM party_state
    GROUP BY Party
),

national_total AS (
    SELECT SUM(seats) AS total_seats
    FROM party_state
)

SELECT
    r.State,
    r.Party AS dominating_party,
    r.seats AS dominating_party_seats,
    np.national_seats,
    ROUND(
        np.national_seats * 100.0 / nt.total_seats,
        2
    ) AS national_contribution

FROM ranked_parties r

JOIN national_party np
    ON r.Party = np.Party

CROSS JOIN national_total nt

WHERE r.rnk = 1
ORDER BY r.State;

SELECT
    State,
    dominating_party,
    dominating_party_seats,
    national_seats,
    national_contribution
FROM state_dominance
WHERE national_contribution < 10
ORDER BY national_contribution DESC;

SELECT
    State, arty
FROM state_dominance
WHERE national_contribution < 8;

# State with low average distributed vote share 
SELECT 
	State,
    COUNT(*) AS seats
FROM ge_2024_results 
WHERE Percentage_of_Votes < 35 AND Result LIKE '%Won%'
GROUP BY State
;


SELECT
    State,
    Party,
    COUNT(*) AS Seats_Won,
    ROUND(AVG(Percentage_of_Votes), 2)
        AS Avg_Winner_Vote_Share
FROM ge_2024_results
WHERE State = 'Punjab'
AND Result LIKE '%Won%'
GROUP BY State, Party
ORDER BY Seats_Won DESC;

WITH Ranked_Candidates AS (
    SELECT
        State,
        Constituency,
        Candidate,
        Party,
        Total_Votes,
        Percentage_of_Votes,
        DENSE_RANK() OVER (
            PARTITION BY Constituency
            ORDER BY Total_Votes DESC
        ) AS Candidate_Rank
    FROM ge_2024_results
    WHERE State = 'Punjab'
)

SELECT *
FROM Ranked_Candidates
WHERE Candidate_Rank <= 3
ORDER BY Constituency, Candidate_Rank;

SELECT 
	Party,
    SUM(Total_Votes) AS Total_votes,
    COUNT(CASE WHEN Result LIKE '%Won%' THEN 1 END) AS Total_seats
FROM ge_2024_results
WHERE State = 'Punjab'
GROUP BY Party
ORDER BY SUM(Total_Votes) DESC
;

# Scenario 1 SAD & BJP Alliance

# CREATE TEMPORARY TABLE  punjab_case
WITH constituency_analysis AS (
    SELECT
        Constituency,

        SUM(CASE
            WHEN Party = 'Bharatiya Janata Party'
            THEN Total_Votes ELSE 0
        END) AS BJP_Votes,

        SUM(CASE
            WHEN Party = 'Shiromani Akali Dal'
            THEN Total_Votes ELSE 0
        END) AS SAD_Votes,

        MAX(CASE
            WHEN Result LIKE '%Won%'
            THEN Party
        END) AS Actual_Winner,

        MAX(CASE
            WHEN Result LIKE '%Won%'
            THEN Total_Votes
        END) AS Actual_Winner_Votes

    FROM GE_2024_Results
    WHERE State = 'Punjab'
    GROUP BY Constituency
)
SELECT
    Constituency,
    BJP_Votes,
    SAD_Votes,

    BJP_Votes + SAD_Votes AS Combined_BJP_SAD_Votes,

    Actual_Winner,
    Actual_Winner_Votes,

    (BJP_Votes + SAD_Votes) - Actual_Winner_Votes
        AS Vote_Difference,

    CASE
        WHEN BJP_Votes + SAD_Votes > Actual_Winner_Votes
        THEN 'Hypothetical BJP-SAD Win'
        ELSE 'Actual Winner Retains Seat'
    END AS Hypothetical_Result

FROM constituency_analysis
ORDER BY Vote_Difference DESC;


SELECT
    Party,
    Total_votes,
    ROUND(Total_votes * 100.0 / SUM(Total_votes) OVER(), 2) AS vote_share,
    total_seats,
    ROUND(total_seats * 100.0 / SUM(total_seats) OVER(), 2) AS seat_share
FROM (
    SELECT
        Party,
        SUM(Total_Votes) AS Total_votes,
        COUNT(CASE WHEN Result LIKE '%Won%' THEN 1 END) AS total_seats
    FROM ge_2024_results
    WHERE State = 'Uttar Pradesh'
    GROUP BY Party
) t
ORDER BY vote_share DESC;

SELECT
	Constituency,
    Actual_Winner,
    Actual_Winner_Votes,
    Combined_BJP_SAD_Votes,
    CASE
		WHEN Vote_Difference > 10000 THEN 'BJP-SAD Win'
        ELSE Actual_Winner
	END AS Hypothetical_result
FROM punjab_case;

select * from punjab_case limit 10;