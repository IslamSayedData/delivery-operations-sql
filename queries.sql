-- Delivery Operations: SQLite queries (deliveries table)
-- 1. Overall on-time rate and average delay
SELECT ROUND(100.0*(1-AVG(is_late)),1) AS ontime_pct, ROUND(AVG(actual_days-planned_days),2) AS avg_delay_days FROM deliveries;
-- 2. Carrier scorecard: volume, on-time %, average cost
SELECT carrier, COUNT(*) AS shipments, ROUND(100.0*(1-AVG(is_late)),1) AS ontime_pct, ROUND(AVG(cost_egp),1) AS avg_cost FROM deliveries GROUP BY carrier ORDER BY ontime_pct;
-- 3. Hub on-time %
SELECT hub, COUNT(*) AS shipments, ROUND(100.0*(1-AVG(is_late)),1) AS ontime_pct FROM deliveries GROUP BY hub ORDER BY ontime_pct;
-- 4. Ship-day effect
SELECT ship_day, ROUND(100.0*(1-AVG(is_late)),1) AS ontime_pct FROM deliveries GROUP BY ship_day;
-- 5. Worst hub + carrier combinations (min 100 shipments)
SELECT hub, carrier, COUNT(*) AS shipments, ROUND(100.0*(1-AVG(is_late)),1) AS ontime_pct FROM deliveries GROUP BY hub, carrier HAVING shipments>=100 ORDER BY ontime_pct LIMIT 5;
-- 6. Rank carriers inside each hub (window function)
SELECT hub, carrier, ontime_pct, RANK() OVER (PARTITION BY hub ORDER BY ontime_pct DESC) AS rank_in_hub
FROM (SELECT hub, carrier, ROUND(100.0*(1-AVG(is_late)),1) AS ontime_pct FROM deliveries GROUP BY hub, carrier);
-- 7. Late rate by distance band
SELECT CASE WHEN distance_km<100 THEN '<100' WHEN distance_km<300 THEN '100-299' ELSE '300+' END AS distance_band,
       ROUND(100.0*AVG(is_late),1) AS late_pct FROM deliveries GROUP BY distance_band;
-- 8. Cost per km by carrier
SELECT carrier, ROUND(SUM(cost_egp)/SUM(distance_km),3) AS cost_per_km FROM deliveries GROUP BY carrier;
