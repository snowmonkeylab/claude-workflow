# Enrolled repos

Repos the Claude worker may build in. Intake uses this list to work out which repo a
feature belongs to; the worker refuses repos that aren't here. Each repo's own
`CLAUDE.md` holds its details (what it is, how to check it, conventions).

To enrol a repo, use the `onboard-repo` skill. To retire one, remove its row.

| Repo | What it is | Also called | Merging deploys? |
| --- | --- | --- | --- |
| `snowmonkeylab/ha-vinyl-collection` | Home Assistant custom integration (HACS) for a vinyl record collection: services, sensors, Lovelace card | vinyl, vinyl collection, HA vinyl | No (releases are cut by hand) |
| `snowmonkeylab/silly-point` | Three.js cricket game that teaches fielding positions, one HTML file | Silly Point, cricket game | **Yes**, GitHub Pages from `main` |
| `snowmonkeylab/gallery-wall-designer` | Gallery wall planner: drag framed prints on a photo of a wall at true scale (private) | gallery wall, wall planner | No |
