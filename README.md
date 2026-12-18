# Slavic Cultures final exam trainer

A study app for the Slavic Cultures final: passage identification (Part I) and essay practice (Part II).
It is one HTML file that runs in your browser. AI grading of your written answers is optional and uses
the Codex CLI with your own ChatGPT account.

## Quick start (no setup, no AI grading)

1. Download this repository: green **Code** button → **Download ZIP**, then unzip. Or `git clone` it.
2. Double-click `Slavic_Exam_Trainer.html`.

Everything works this way except the "Grade with Codex" buttons: you grade your own speaker, theme and
essay answers against the model answers.

## What is in it

- **Identify**: a passage (or a written description of a film scene) appears and you name the work.
  Three modes, and each passage climbs through them as you get it right:
  1. pick the title from the exam's title bank;
  2. pick the title and the author or director from lists;
  3. type both from memory (spelling and accents are forgiven).

  After each one you can answer parts B and C of the exam (speaker and characters, themes) and compare
  with a model answer. Missed passages come back sooner; known ones are spaced out.
- **Mock exam**: ten items, answer seven, scored out of 49 like the real Part I.
- **Essays**: theme → texts, five-minute outline, full timed essay, a two-essay planner that checks the
  exam's rules (3–4 texts each, at least five different texts overall), pairings and evidence recall.
- **Progress**: mastery per work and the texts you keep mixing up, with a button to drill a pair.
- **History**: what you typed, with the AI feedback you asked for.

The default deck is the post-midterm works, which are the only ones eligible for identifications.
"All texts" adds the pre-midterm works.

## AI grading with Codex (optional)

With this on, Codex reads your speaker/theme answers, outlines and essays and returns a score with
specific things to fix. It takes about 10 seconds per answer.

You need:

- **Python 3** (already on most Macs: check with `python3 --version`).
- **The Codex CLI**, signed in with a ChatGPT account whose plan includes Codex, or with an OpenAI API key.

### 1. Install the Codex CLI

With Node.js installed:

```
npm install -g @openai/codex
```

Other install options (Homebrew, direct download) are in OpenAI's instructions:
https://developers.openai.com/codex/cli

### 2. Sign in

```
codex login
```

A browser window opens: choose **Sign in with ChatGPT** and log in. Grading counts against your own
Codex usage.

### 3. Check that it works

```
codex exec --skip-git-repo-check "Reply with the single word: ready"
```

You should see `ready` after a few seconds. If you get a login or plan error, fix that before going on.

### 4. Start the trainer with grading on

- **Mac**: double-click `Start Trainer.command`. If macOS refuses to open it (this happens with ZIP
  downloads), right-click it → **Open**, or use the Terminal command below.
- **Any system**, in a terminal opened in this folder:

  ```
  python3 grade_server.py
  ```

  On Windows use `python grade_server.py`.

Your browser opens at http://127.0.0.1:8765. Leave the terminal window open while you study and press
Ctrl+C in it to stop.

"Grade with Codex" buttons now appear after you type a speaker or theme answer and reveal the model,
on the mock exam's grading page, and in the essay drills.

### Good to know

- **Use one way of opening the app.** Progress is stored by your browser separately for the
  double-clicked file and for the http://127.0.0.1:8765 address. If you want AI grading, always start
  it with the launcher.
- **Privacy.** Your answers, and the short passage they are about, are sent to OpenAI through your Codex
  login. Nothing else leaves your computer. The helper accepts requests only from the trainer page on
  your own machine, and Codex runs read-only in an empty temporary folder.
- **Your answers are saved** in the History tab and, when the launcher is running, in
  `answers_log.jsonl` in this folder.
- **Treat the grades as a strict second reader**, not as a prediction of your mark. Codex grades against
  the model answers in the app, not against the professor's rubric.

### Troubleshooting

| What you see | What to do |
|---|---|
| "AI grading is off in this window" | You opened the HTML file directly. Start with the launcher and use the http://127.0.0.1:8765 tab. |
| "Grading failed: Codex returned nothing…" | Run the check in step 3. Usually you are not signed in (`codex login`) or the plan has no Codex access. |
| `codex: command not found` | The CLI is not installed or not on your PATH. Redo step 1, then open a new terminal. |
| "The trainer already seems to be running" | It is: use the tab that just opened, or stop the other terminal window first. |
| Port 8765 is used by something else | Change `PORT` near the top of `grade_server.py`. |

## Caveats about the content

- Passages are taken from the course readings. The model answers for speaker, themes and "how to
  recognise it" were drafted with AI from a student's study guide, so check anything that looks off
  against your own notes.
- Film cards are written scene descriptions standing in for stills, and some rely on general knowledge
  of the films rather than course notes. One real still is included (*October*).
- Essay prompts other than the two official samples are predictions.

## Adding stills or editing cards

- Put images in `stills/<work id>/` (ids: `october`, `marble`, `plastic`, `noman`, `debt`, `turbofolk`,
  `hiphop`). An optional `.txt` file with the same name holds three lines: who appears / theme / how to
  recognise it.
- Cards live in `data/cards_*.json`, essay material in `data/essay.json`, and the app itself in
  `src/app.html`.
- Rebuild the single file with:

  ```
  python3 build.py
  ```
