# Slavic Cultures final exam trainer

A study app for the Slavic Cultures final: passage identification (Part I) and essay practice (Part II).
It is one HTML file that runs in your browser. AI grading of your written answers is optional and uses
either the Codex CLI (your ChatGPT account) or the Antigravity CLI (your Google account).

## Windows: one-step setup

Open **PowerShell** (Start menu, type "PowerShell"), paste this one line and press Enter:

```
irm https://raw.githubusercontent.com/markhryt/slavic-prep/main/setup.ps1 | iex
```

That is all. You do not need git, Python or a download first. The script:

1. puts the trainer in a `slavic-prep` folder in your user folder;
2. installs Python if you do not have it;
3. asks which AI grader you want (1 = Antigravity with a Google account, 2 = Codex with a ChatGPT
   account, 3 = none), installs it, opens the sign-in page, and checks that it really answers;
4. opens the trainer in your browser and puts a **Slavic Exam Trainer** shortcut on your Desktop.

If a step fails, the script tells you and opens the trainer anyway, without AI grading. Leave the
PowerShell window open while you study.

**Next time:** double-click the Desktop shortcut, or paste the same line again (this also updates the
trainer; your saved answers are kept).

If it says Python is not available yet right after installing it, open a new PowerShell window and
paste the line again. To switch grader later, run `$env:GRADER = "codex"` (or `"agy"`, or `"none"`)
before pasting the line.

Already have the folder? Double-click `Start Trainer (Windows).bat` inside it.

## Quick start (no setup, no AI grading)

1. Download this repository: green **Code** button → **Download ZIP**, then unzip. Or `git clone` it.
2. Double-click `Slavic_Exam_Trainer.html`.

Everything works this way except the AI grading buttons: you grade your own speaker, theme and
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

## AI grading (optional)

With this on, an AI grader reads your speaker/theme answers, outlines and essays and returns a score
with specific things to fix. You need **Python 3** (already on most Macs: check with
`python3 --version`) and **one** of the two graders below. Pick whichever account you already have.

### Option A: Codex (ChatGPT account)

Tested: this is what the app was built with. About 10 seconds per answer.

1. Install the Codex CLI. With Node.js installed:

   ```
   npm install -g @openai/codex
   ```

   Other install options are in OpenAI's instructions: https://developers.openai.com/codex/cli

2. Sign in. A browser window opens: choose **Sign in with ChatGPT**. Your plan has to include Codex
   (or use an OpenAI API key). Grading counts against your own usage.

   ```
   codex login
   ```

3. Check that it works. You should see `ready` after a few seconds:

   ```
   codex exec --skip-git-repo-check "Reply with the single word: ready"
   ```

### Option B: Antigravity (Google account)

Not tested on a real install: the integration follows Google's headless-mode documentation
(https://antigravity.google/docs/cli/headless), so do the check in step 3 before relying on it.

1. Install the Antigravity CLI (the command is called `agy`).

   macOS or Linux:

   ```
   curl -fsSL https://antigravity.google/cli/install.sh | bash
   ```

   Windows PowerShell:

   ```
   irm https://antigravity.google/cli/install.ps1 | iex
   ```

   Open a new terminal afterwards and confirm with `agy --version`.

2. Sign in with your Google account, then confirm you are signed in:

   ```
   agy login
   agy login --status
   ```

   If `agy` asks whether to trust a folder the first time you run it, run `agy` once by itself,
   answer the prompt, and quit.

3. Check that headless mode works. This must print a line of JSON containing `"status":"SUCCESS"`
   within about a minute:

   ```
   agy -p "Reply with the single word: ready" --output-format json
   ```

   If it hangs or prints `interrupted`, that is a known problem with some `agy` versions when run
   from another program: update `agy`, and if it still hangs use Codex instead.

### Start the trainer with grading on

- **Mac**: double-click `Start Trainer.command`. If macOS refuses to open it (this happens with ZIP
  downloads), right-click it → **Open**, or use the Terminal command below.
- **Any system**, in a terminal opened in this folder:

  ```
  python3 grade_server.py
  ```

  On Windows use `python grade_server.py`.

The launcher uses Codex if it is installed, otherwise Antigravity. To choose yourself:

```
python3 grade_server.py --grader agy
python3 grade_server.py --grader codex
```

The terminal prints which grader it found. Your browser opens at http://127.0.0.1:8765. Leave the
terminal window open while you study and press Ctrl+C in it to stop.

Grade buttons now appear after you type a speaker or theme answer and reveal the model, on the mock
exam's grading page, and in the essay drills.

### Good to know

- **Use one way of opening the app.** Progress is stored by your browser separately for the
  double-clicked file and for the http://127.0.0.1:8765 address. If you want AI grading, always start
  it with the launcher.
- **Privacy.** Your answers, and the short passage they are about, are sent to OpenAI (Codex) or Google
  (Antigravity) through your own login. Nothing else leaves your computer. The helper accepts requests
  only from the trainer page on your own machine, and the grader runs in an empty temporary folder:
  Codex in a read-only sandbox, Antigravity with no actions pre-approved.
- **Your answers are saved** in the History tab and, when the launcher is running, in
  `answers_log.jsonl` in this folder.
- **Treat the grades as a strict second reader**, not as a prediction of your mark. The grader works
  from the model answers in the app, not from the professor's rubric.

### Troubleshooting

| What you see | What to do |
|---|---|
| "AI grading is off in this window" | You opened the HTML file directly. Start with the launcher and use the http://127.0.0.1:8765 tab. |
| "Grading failed: Codex returned nothing…" | Run the Codex check in step 3. Usually you are not signed in (`codex login`) or the plan has no Codex access. |
| "Grading failed: Antigravity returned nothing / did not finish…" | Run the Antigravity check in step 3. Usually you are not signed in (`agy login`), or your `agy` version hangs in headless mode. |
| "Antigravity took too long" | The same headless hang: update `agy` or switch to Codex. |
| "No grader is installed" or `command not found` | The CLI is not installed or not on your PATH. Redo step 1, then open a new terminal. |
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
