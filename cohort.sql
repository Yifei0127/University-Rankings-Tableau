-- Input: US school x edition. Match names literally after trimming.
CREATE VIEW endpoints AS
SELECT a.School, a.Edition AS Base, a.Students AS StartSize,
 a.Ratio AS StartRatio, a.Intl AS StartIntl, b.Students AS EndSize,
 b.Ratio AS EndRatio,b.Intl AS EndIntl,
 100.0*(b.Students-a.Students)/a.Students AS Growth,
 ROUND(b.Ratio-a.Ratio,1) AS Shift, b.Intl-a.Intl AS IntlChange,
 (SELECT COUNT(*) FROM campus c WHERE c.School=a.School AND c.Edition BETWEEN a.Edition AND 2026) AS Reports
FROM campus a JOIN campus b ON a.School=b.School AND b.Edition=2026
WHERE a.Edition IN (2020,2022,2024);

CREATE VIEW matched AS
WITH bands(Band) AS (VALUES (15),(20),(25),(30))
SELECT f.School AS Focus, p.*, Band,
 CASE WHEN p.School=f.School THEN 'Selected' ELSE 'Peer' END AS Grouping,
 RANK() OVER(PARTITION BY f.School,p.Base,Band ORDER BY p.Growth DESC) AS Position
FROM endpoints f JOIN endpoints p ON f.Base=p.Base CROSS JOIN bands
WHERE f.School IN ('Northeastern University, US','Boston University','Syracuse University',
 'Drexel University','Georgia Institute of Technology','University of Miami')
 AND 100*ABS(p.StartSize-f.StartSize)<=Band*f.StartSize;

CREATE VIEW trajectories AS
SELECT m.Focus,m.Base,m.Band,m.Grouping,c.Edition,c.School,c.Students,c.Ratio,c.Intl,
 100.0*(c.Students-m.StartSize)/m.StartSize AS Growth,
 ROUND(c.Ratio-m.StartRatio,1) AS Shift,c.Intl-m.StartIntl AS IntlChange
FROM matched m JOIN campus c ON c.School=m.School AND c.Edition>=m.Base;
