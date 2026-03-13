# TASKSPEC: Substack Publisher + Audience Feedback Loop

## Priority: MEDIUM
## Complexity: L3

## Requirements:
1. Add Substack publisher to /skills/newsroom/lib/publishers/
2. Use headless browser (puppeteer/playwright) to log into Substack and publish
3. After publishing, scrape Substack for engagement metrics (views, likes, comments)
4. Feed metrics into analytics_snapshot system
5. Connect to learning_loop.js to iteratively learn what posts work best
6. Store feedback in database for trend_score weighting

## Existing Infrastructure:
- Publishing framework: /skills/newsroom/lib/publishers/ (beehiiv.js, drupal.js exist)
- Analytics: /skills/newsroom/lib/analytics_snapshot.js
- Learning loop: /skills/newsroom/content_v2/learning_loop.js
- Trend system: /skills/newsroom/trends/

## Acceptance Criteria:
- [ ] substack.js publisher module created
- [ ] Can publish draft to Substack via headless browser
- [ ] Can scrape engagement metrics from published post
- [ ] Analytics snapshot captures Substack metrics
- [ ] Learning loop receives feedback data
