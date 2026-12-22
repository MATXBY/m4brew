# M4Brew

**Brew better audiobooks.**

M4Brew turns folders of audiobook files into single `.m4b` files with chapters. It runs in Docker and you use it from a web page, with no command line needed. The results suit Plex, Jellyfin, Audiobookshelf and other players that support M4B.

| Espresso theme | 12 themes to choose from |
|--------|--------|
| ![Tasks page in the Espresso theme](docs/screenshots/Home_1.png) | ![Tasks page in other themes](docs/screenshots/Home_2.png) |

| While converting | History |
|------------|----------|
| ![Conversion in progress](docs/screenshots/Task_Convert.png) | ![Full log of a past job](docs/screenshots/Task_History.png) |

## What it does

- Joins MP3, FLAC, Opus, M4A or split M4B files into one M4B (AAC) per book, with chapters.
- Works out the part order from file names, then from track tags. If the order still isn't clear, it skips the book and tells you.
- Joins M4B parts without re-encoding when their audio formats match.
- Keeps cover art that is stored inside the source files.
- Checks that each new file is as long as its sources before moving them.
- Shows live progress, and keeps the full log of the last 100 jobs.

## How your folders must look

```text
Audiobooks/
└── Author Name/
    └── Book Title/
        └── audio files
```

Point M4Brew at the top folder (`Audiobooks` here), not at an author or a single book.

## Install on Unraid

1. Add a container using [`templates/m4brew.xml`](templates/m4brew.xml).
2. Set **Audiobooks** to the folder that holds your author folders.
3. Apply, then open the web page on port `8586`.
4. Under **Settings**, set **Mapped folder** to `/audiobooks`.

## Install with Docker Compose

Copy [`docker-compose.example.yml`](docker-compose.example.yml) to a new folder as `docker-compose.yml`, change the audiobooks path, then run:

```bash
docker compose up -d
```

Open `http://<your-server>:8586` and set **Mapped folder** under **Settings**.

The `docker-compose.yml` in this repository is the developer's own setup and won't work elsewhere without changes.

## Tasks

Each task has two buttons. **Test** shows what would happen and changes nothing. **Run** does it.

| Task | What it does |
|---|---|
| **Convert to m4b** | Makes one M4B per book and moves the original files into a `_backup_files` folder inside the book |
| **Rename books** | Renames M4B files to `Book - Author.m4b` |
| **Remove backups** | **Permanently deletes** the `_backup_files` folders, so check your new files first |

## Settings on the web page

| Setting | What it does |
|---|---|
| Mapped folder | The audiobook folder to work on |
| Audio tracks | Match the source, mono or stereo |
| Bitrate | Match the source, or 32 to 320 kbps |
| Files at once | How many files of a book to convert together (default 4) |
| Theme and effect | How the page looks |

## Environment variables

| Variable | Default | What it does |
|---|---|---|
| `PUID` / `PGID` | `1000` / `1000` | User and group that own the files M4Brew creates (the Unraid template uses `99` / `100`) |
| `UMASK` | `022` | Permissions for new files (the Unraid template uses `000`) |
| `AUTH_PASSWORD` | none | Asks for this password before showing the page; any username works |
| `CONVERT_TIMEOUT_SECS` | `1800` | Seconds a book may take before it is stopped and marked failed |

## Safety

- There is no login unless you set `AUTH_PASSWORD`. Don't expose M4Brew to the internet.
- The web app runs as the user you choose, not as root, and doesn't need access to the Docker socket.
- To back up M4Brew itself, copy the `/config` folder. It holds the settings and job history.

## Help

[Open an issue](https://github.com/MATXBY/m4brew/issues) and include the job's log from the History page.

## Credits

M4Brew relies on [m4b-tool](https://github.com/sandreas/m4b-tool) and [tone](https://github.com/sandreas/tone) by sandreas, and on [FFmpeg](https://ffmpeg.org). Each has its own licence.

## Licence

[MIT](LICENSE)
