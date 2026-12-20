I will remove only the root manifest publication guard and its preceding Guard comment.
The root manifest already declares version 0.1.2; release history needs no edit.
I will verify the exact diff and run the repository gate without publishing.
The focused assertion failed before the edit and passed after exactly the two guard lines were removed; version consistency and initial gate checks pass, with the remaining gate running.
The gate has passed metadata, version consistency, lint, ARM64 batch, and C smoke checks; Rust workspace tests are next, with no failures requiring changes.
