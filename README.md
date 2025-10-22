# Streaming Analytics Services

Blockchain solution designed to track viewing behavior and optimize content recommendations for streaming platforms.

**How It Works**
The track-view function captures each viewing session, distinguishing between new and returning viewers while accumulating watch-time metrics. Uses default-to pattern for handling non-existent content entries, automatically initializing metrics on first view. The system maintains dual tracking - aggregate content metrics and individual viewer engagement per content piece.

**Technical Implementation**
Composite map keys (viewer + content-id) enable granular engagement tracking. The generate-recommendation function creates owner-controlled suggestions with relevance scores capped at 100. Leverages conditional logic within map-set operations to handle metric updates efficiently without separate existence checks.
