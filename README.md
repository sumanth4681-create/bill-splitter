# Bill Splitter

Take a photo of a group receipt, let everyone tick what they had, and see what each person owes.

Most bill splitters divide the total evenly. This one splits each item only among the people who had it. Anything nobody claims is shared by everyone, and the calculated shares always add up to the receipt total.

## What it does

- **Reads the receipt** with Google Document AI, or with a free AI model running on your own computer.
- **Lets friends claim their own items** from their phones through a link or QR code.
- **Does the math in plain code.** AI only reads the photo. It never decides who owes what.
- **Shows mistakes.** If the rows don't match the receipt total, it tells you, and you can fix the row.

Built with Python, FastAPI, Streamlit and SQLite.

## Run it

Setup, sharing, tests and security notes are in the [app README](bill-splitter/README.md).

## What's in this repo

| Folder | Contents |
|---|---|
| [`bill-splitter/`](bill-splitter/) | The app and its tests |
| [`devpost/`](devpost/) | The plans written before and during the build |
| `.agents/`, `.claude/`, `skills/` | Lesson files from the hackathon course ([about the course](devpost/COURSE.md)) |

I built this for Devpost's *Build With AI: Basics* hackathon. It's a proof of concept: there are no accounts or payments, and anyone with a bill's share link can pick any name on it.
