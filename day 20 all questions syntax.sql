-- 1.Calculate running total of patients admitted by week for each service.
use hospital;
SELECT
    service,
    week,
    patients_admitted,
    SUM(patients_admitted) OVER (
        PARTITION BY service
        ORDER BY week
    ) AS cumulative_admissions
FROM services_weekly
ORDER BY service, week;


-- 2.Find the moving average of patient satisfaction over 4-week periods.
SELECT
    service,
    week,
    patient_satisfaction,
    ROUND(AVG(patient_satisfaction) OVER (
        PARTITION BY service
        ORDER BY week
        ROWS BETWEEN 3 PRECEDING AND CURRENT ROW
    ), 2) AS moving_avg_4week
FROM services_weekly
ORDER BY service, week;


-- 3.Show cumulative patient refusals by week across all services.
WITH patients_refused AS (
    SELECT
        week,
        SUM(patients_refused) AS total_refusals_this_week
    FROM services_weekly
    GROUP BY week
)
SELECT
    week,
        patients_refused,
    SUM(patients_refused) OVER (
        ORDER BY week
    ) AS cumulative_refusals
FROM services_weekly
ORDER BY week;


-- ### Daily Challenge:

-- **Question:** Create a trend analysis showing for each service and week: week number, 
-- patients_admitted, running total of patients admitted (cumulative), 3-week moving average 
-- of patient satisfaction (current week and 2 prior weeks), and the difference between 
-- current week admissions and the service average. Filter for weeks 10-20 only.
SELECT
    service,
    week,
    patients_admitted,
    -- 1. Running Total (Cumulative Admissions)
    SUM(patients_admitted) OVER (
        PARTITION BY service
        ORDER BY week
    ) AS cumulative_admissions,
    -- 2. 3-Week Moving Average of Patient Satisfaction
    ROUND(AVG(patient_satisfaction) OVER (
        PARTITION BY service
        ORDER BY week
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ), 2) AS moving_avg_3week_satisfaction,
    -- 3. Service Average Admissions (Overall)
    AVG(patients_admitted) OVER (PARTITION BY service) AS service_overall_avg,
    -- 4. Difference from Service Average
    patients_admitted - AVG(patients_admitted) OVER (PARTITION BY service) AS diff_from_service_avg
FROM services_weekly
-- 5. Filter for Weeks 10 through 20
WHERE week BETWEEN 10 AND 20
ORDER BY service, week;