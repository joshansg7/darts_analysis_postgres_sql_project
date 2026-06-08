-- Which Players Have Improved Their Rank The Most?
WITH ranking_changes AS (
	SELECT 
		p.player_name,
		pr.ranking_date,
		pr.ranking_position,
		LAG(pr.ranking_position) OVER (
			PARTITION BY pr.player_id
			ORDER BY pr.ranking_date
		) AS previous_ranking
	FROM player_rankings pr
	JOIN players p
		ON pr.player_id = p.player_id
)

SELECT
	player_name,
	ranking_date,
	previous_ranking,
	ranking_position,
	previous_ranking - ranking_position AS ranking_improvement
FROM ranking_changes
WHERE previous_ranking IS NOT NULL
ORDER BY ranking_improvement DESC

-- Which player had the highest checkout percentage per tournament?
WITH highest_player_average_checkout_score_per_tournament AS (
	SELECT p.player_name, t.tournament_name, AVG(mps.checkout_percentage) AS avg_checkout_percentage FROM
	match_player_stats mps
	JOIN players p
	ON p.player_id = mps.player_id
	JOIN matches m
	ON mps.match_id = m.match_id
	JOIN tournaments t
	ON t.tournament_id = m.tournament_id
	GROUP BY p.player_name, t.tournament_name
	ORDER BY p.player_name
)

SELECT h.player_name, h.tournament_name, h.avg_checkout_percentage,
RANK() OVER (PARTITION BY h.tournament_name ORDER BY h.avg_checkout_percentage DESC) AS checkout_rank
FROM highest_player_average_checkout_score_per_tournament h;


-- Players With Most Wins
SELECT p.player_name, COUNT (*) AS wins
FROM matches m
JOIN players p
ON m.winner_player_id = p.player_id
GROUP BY p.player_name
ORDER BY wins DESC;


