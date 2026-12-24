# Paper Viewer

[한국어](README.md) | **English**

A local PDF viewer for reading English papers. **Select a paragraph, figure, or equation and get a Korean translation or explanation right beside the page.** It runs on your own computer and gets its answers through [Claude Code](https://code.claude.com/docs), signed in with your own account.

> **The interface and the answers are in Korean.** This manual gives the English meaning next to each Korean button name.

![The key sentences in the paper and the matching sentences in the translation share the same colors](docs/img/translate.png)

**Contents**: [Install and run](#install-and-run) · [How it works](#how-it-works) · [Using the viewer](#using-the-viewer) · [Shortcuts](#shortcuts) · [Records and updates](#records-and-updates) · [Troubleshooting](#troubleshooting) · [Good to know](#good-to-know) · [License](#license)

---

## Install and run

### What you need

- Windows or macOS (tested on Windows 11; not yet tested on a real Mac)
- An internet connection
- A paid Claude plan (Pro, Max, and so on) or an API key. The free plan does not include Claude Code, so translation and explanation will not work with it.
- The papers you want to read, as PDFs (this repository contains no papers)

If Python or Claude Code is missing, the installer sets it up for you.

### 1. Download

Click **Code → Download ZIP** at the top of this page and unzip the file. Move the unzipped folder to where you want to keep it.

### 2. Install and start

**Windows**

1. Double-click `설치_윈도우.bat` (Windows installer). You only do this once. The viewer opens by itself when setup finishes; press any key to close the setup window.
2. From then on, double-click `논문뷰어.bat` (Paper Viewer) to start it.

If "Windows protected your PC" appears, click **More info → Run anyway**. Windows shows this because the file came from the internet.

**macOS**

1. Double-click `논문뷰어.command` (Paper Viewer). The first time, it installs what it needs and then opens.
2. From then on, double-click the `논문뷰어.command` that appears on your desktop.

If macOS says it cannot verify the file, click **Done**, then open **System Settings → Privacy & Security**, scroll to the bottom, and click **Open Anyway**.

Setup messages are in Korean. On Windows, a message starting with "설치가 끝났습니다" means setup finished, and one starting with "멈췄습니다" means it stopped because of an error. If a message mentions `claude auth login`, you still need to sign in (step 3).

### 3. Sign in to Claude Code

Skip this if you already use Claude Code. Otherwise, run the command below once and sign in through the browser window that opens.

- Windows: find **PowerShell** in the Start menu, open it, and run the command.
- macOS: open the **Terminal** app and run the command.

```
claude auth login
```

If `claude` is not found, use its full path.

```powershell
# Windows
& "$env:USERPROFILE\.local\bin\claude.exe" auth login
```

```bash
# macOS
~/.local/bin/claude auth login
```

You can read papers without signing in. If you ask for a translation or explanation, you will see this message, which tells you to run `claude auth login`. After signing in, click **다시 시도** (Try again).

<img src="docs/img/login.png" width="460" alt="Message saying that Claude Code is not signed in">

### 4. Add papers

Put your PDFs in the **same folder** as the start file. Subfolders work too, but moving a PDF later hides its records, so choose its place at the start. If the viewer is already open, refresh the page (`F5` on Windows, `Command+R` on macOS) to see new files in the list.

```
paper-viewer/
├─ 논문뷰어.bat          starts the viewer on Windows
├─ 논문뷰어.command      starts the viewer on macOS
├─ my-paper.pdf          ← put your PDFs here
├─ 주석본/               exported PDF copies (created on first export)
└─ 논문뷰어/              program folder
   └─ 기록/              translations, highlights, notes (created on first save)
```

### 5. Quit

Close the black window named Paper Viewer, which sits minimized in the taskbar. On macOS, close the Terminal window that opened with the viewer. Closing only the browser page leaves the program running.

---

## How it works

![Text moves from the browser page to Paper Viewer, to Claude Code, and to Claude](docs/img/how.png)

The large frame is your computer; only Claude is outside it. The boxes from left to right are the browser page, Paper Viewer, Claude Code, and Claude. The arrows are 1 selected text, 2 request, 3 internet, and 4 answer. Your PDF is above; the records folder and the exported copies are below.

1. You select a paragraph or figure on the page.
2. Paper Viewer passes your selection, plus the surrounding text needed to understand it, to Claude Code.
3. Claude Code asks Claude, using your own account.
4. The answer appears as it is written and is saved in the `기록` (records) folder on your computer.

The page is served at an address that only your computer can open (`127.0.0.1`), so nobody else can connect to it.

### What is sent to Claude

| Feature | Text that is sent |
|---|---|
| Translate, explain | Your selection, plus the text of the previous, current, and next pages |
| Equation walkthrough, questions | Your selection, plus the text of the whole paper. For very long documents such as books, page 1, the current page, and up to 8 pages before and after it |
| Figure and equation selection | The text above, plus an image of the area you drew |
| Key sentences | Every sentence in the paper. For long documents, 16 pages starting from the current one |

The PDF file name, any question or request you type, and earlier messages in the same card are sent as well. A follow-up question under a translation or explanation sends the whole paper, just like any other question.

Reading, highlighting, taking notes, previewing citations, and exporting a PDF send nothing. **Do not use translation, explanation, equation walkthrough, questions, or key sentences on documents that must stay private.**

---

## Using the viewer

### The screen

![The main screen with numbered labels](docs/img/home.png)

| No. | Button | What it does |
|---|---|---|
| 1 | (paper list) | Choose a paper |
| 2 | (page number) | Go to a page |
| 3 | − / + | Zoom. **폭 맞춤** next to it means "fit width" |
| 4 | 그림·수식 선택 | Select a figure, table, or equation by drawing a box |
| 5 | 핵심 표시 | Find and color the key sentences |
| 6 | 이 쪽 번역 | Translate the whole current page |
| 7 | Opus | Choose the model that answers |
| 8 | 도움말 | Help and release notes |
| 9 | 형광펜·메모 | See all highlights and notes |
| 10 | PDF로 내보내기 | Export a PDF copy with your marks |
| 11 | 이 논문에 대해 물어보기 | Ask about the whole paper |

When you select something, a small menu appears with these buttons.

| Button | Meaning | Button | Meaning |
|---|---|---|---|
| 번역 | Translate | (color dots) | Highlight |
| 설명 | Explain | 메모 | Note |
| 수식 풀이 | Equation walkthrough | 지우기 | Remove (only when you click an existing mark) |
| 질문 | Ask a question | | |

Other labels you will see:

| Label | Meaning | Label | Meaning |
|---|---|---|---|
| 번역·질문 | Translations and questions (tab) | 묻기 | Ask (send button) |
| 모두 | All pages | 이어서 묻기 | Ask a follow-up |
| 5쪽 | Page 5 | 복사 | Copy |
| 논문 질문 | Questions about the whole paper | 메모 고치기 | Edit note |
| 새로운 점 / 방법 / 결과 | New / Method / Result | 다시 시도 | Try again |
| 되돌리기 | Undo | 닫기 | Close |

### 1. Select text

<img src="docs/img/pick.png" width="820" alt="Clicking a paragraph selects it and opens a small menu">

**Click once** to select a whole paragraph (1). To select only part of it, **drag** over the text. The menu appears next to your selection (2).

### 2. Translate

Select text and click **번역** (Translate). The picture at the top of this manual shows a paragraph (1) and its translation (2).

Sentences marked as key sentences or highlighted in the paper get the **same color** in the translation, so you can match them at a glance. To translate a full page, click **이 쪽 번역** (Translate this page) at the top.

### 3. Get an explanation

![An explanation of the selected paragraph on the right](docs/img/explain.png)

Select text (1) and click **설명** (Explain). The explanation starts with the main point.

### 4. Ask a question

![A question about the selected paragraph and its answer](docs/img/ask.png)

Select text (1), click **질문** (Ask), and type your question. You can ask follow-up questions in the box below the answer.

To ask about the whole paper, select nothing and type in the box at the bottom right (1), then click **묻기** (Ask). Where the paper supports the answer, page numbers are included.

<img src="docs/img/ask-paper.png" width="440" alt="A question about the whole paper and its answer">

### 5. Understand figures and tables

![Drawing a box around a figure](docs/img/region.png)

Click **그림·수식 선택** (Select figure or equation) (1), draw a box around the figure (2), and click **설명** (Explain) (3).

![Numbered outlines on the figure match the numbers in the explanation](docs/img/figure.png)

Each part of the figure gets a numbered outline, and the explanation uses the same numbers. Click **테두리 끄기** (Hide outlines) to hide them and **테두리 켜기** (Show outlines) to bring them back.

### 6. Walk through an equation

<img src="docs/img/math-pick.png" width="820" alt="Drawing a box around an equation and choosing the walkthrough">

Drawing a box is the most reliable way to select an equation. Draw it (1) and click **수식 풀이** (Equation walkthrough) (2).

![A table showing how to read each symbol and what it means](docs/img/math.png)

You get, in order: how to read the whole equation aloud, how to read each symbol and what it means, why the equation has that form, and a small worked example with numbers.

### 7. Mark key sentences

![Settings for finding key sentences](docs/img/key-setting.png)

Click **핵심 표시** (Mark key sentences) (1) and choose how many to find (2): **적게** (few), **보통** (normal), or **촘촘하게** (many). If you want something in particular, describe it (3), then click **찾기** (Find) (4).

![Key sentences marked in color](docs/img/key-result.png)

New contributions are orange, methods are blue, and results are green. In the bar at the bottom (1) you can turn each color on or off and jump with **이전** (previous) and **다음** (next). Click a marked sentence to add a note to it.

After the first search, **핵심 표시** turns the marks on and off. To search again, click **찾기 설정** (Search settings) in the bar. A new search replaces marks without notes and keeps sentences that have one. To keep every current mark, check **지금 표시는 그대로 두고 더하기** (Keep current marks and add more).

### 8. Highlights and notes

<img src="docs/img/memo.png" width="820" alt="Highlighting text and writing a note">

Select text and click a color (1) to highlight it. Click **메모** (Note) to open a note box (2); click outside the box to save. To remove a highlight, click it and then **지우기** (Remove).

![All highlights and notes in one list](docs/img/marks.png)

Everything you mark is collected under **형광펜·메모** (Highlights and notes) (1). Use the page buttons (2) to show one page only, and click a sentence to jump to it.

### 9. Review page by page

<img src="docs/img/pages.png" width="440" alt="Only the items from page 5">

Click a page button (1) at the top right to see only the translations, questions, and notes from that page; **모두** (All) shows everything again. Click a folded line to open its answer. To remove an item, click **삭제** (Delete), then click again when it changes to **정말 삭제** (Really delete).

### 10. Preview citations

<img src="docs/img/cite.png" width="820" alt="Clicking a citation number shows the cited paper">

Click a citation number such as `[44]` (1) to see which paper it is, with links (2) to **arXiv에서 열기** (Open in arXiv) or **Google Scholar에서 찾기** (Search Google Scholar).

### 11. Export to PDF

![Message saying that the PDF copy was saved](docs/img/export.png)

Click **PDF로 내보내기** (Export to PDF) (1) to save a copy with your marks and answers in the `주석본` (annotated copies) folder. Click **폴더 열기** (Open folder) (2) in the message to go straight there. The original PDF is not changed.

<img src="docs/img/export-copy.png" width="640" alt="A page of the exported PDF copy">

Highlights, key sentences, and figure outlines appear in place. Translations and explanations open when you click the note icons in the margin. Exporting again replaces only the copy. If you added something to the copy in another app, that copy is kept and a new one is made under a different name.

### 12. Help

<img src="docs/img/help-news.png" width="600" alt="Help window with release notes for each version">

**도움말** (Help) at the top right opens a window in Korean with two tabs: **쓰는 법** (How to use) and **업데이트** (Updates).

---

## Shortcuts

Use these while something is selected. They also work while Korean input is turned on.

| Key | Action | Key | Action |
|---|---|---|---|
| `T` | Translate | `H` | Highlight |
| `E` | Explain | `M` | Note |
| `F` | Equation walkthrough | `R` | Select a figure or equation (no selection needed) |
| `Q` | Ask | `Esc` | Close |

---

## Records and updates

- Translations, questions, highlights, and notes are saved per paper in `논문뷰어/기록`. Copy that folder to back them up.
- Records are matched by PDF file name and folder. **If you rename a PDF or move it to another folder, its records disappear from view.** Restore the original name and location and they return.
- Records on different computers are not merged automatically.

### Update to a new version

Quit the viewer first, then download the new version. Replacing the whole `논문뷰어` folder can delete the `기록` folder inside it, so do this instead:

- **Windows**: from the new `논문뷰어` folder, copy only `server.py` and `index.html` over the ones you use. If other files need replacing, the release notes (in Korean) will name them.
- **macOS**: double-click `논문뷰어.command` in the newly downloaded folder. It brings over the records and papers from the old folder and points the desktop shortcut to the new one. PDFs in subfolders are not copied, so move those yourself. Keep the old folder until the new viewer opens.

Changes are listed in the [release notes](패치노트.md) (in Korean).

### What gets installed, and how to remove it

| | Where the viewer keeps its components |
|---|---|
| Windows | `%LOCALAPPDATA%\paper-viewer` |
| macOS | `~/Library/Application Support/paper-viewer` |

To remove the viewer, delete that folder and the folder you downloaded. On macOS, also delete `논문뷰어.command` from your desktop. Copy your records first if you want to keep them. Python (on Windows) and Claude Code are installed as regular programs, and only if they were missing, so remove them separately. On macOS, Python is downloaded with [uv](https://github.com/astral-sh/uv).

---

## Troubleshooting

| What you see | What to do |
|---|---|
| "아직 PDF가 없습니다" (No PDFs yet) | Put a PDF in the folder that has the start file and refresh the page (`F5` on Windows, `Command+R` on macOS). |
| "로그인되어 있지 않습니다" (Not signed in) | Run `claude auth login` in PowerShell (Terminal on macOS). |
| "claude 프로그램을 찾지 못했습니다" (Claude Code not found) | Run the installer again. It skips anything already installed. |
| "install.ps1 not found" | You ran the installer without unzipping. Unzip everything and run it from that folder. |
| "8765번 포트를 다른 프로그램이 쓰고 있습니다" (Port 8765 is in use) | Close the other program or restart your computer, then try again. |
| "사용량 한도에 걸렸거나 서버가 붐빕니다" (Usage limit reached or servers busy) | Wait and try again, or switch the model at the top to Sonnet or Haiku. |
| "뷰어 프로그램이 꺼진 것 같습니다" (The viewer seems to have stopped) | Start it again. Leave the page open and unsaved records will be saved automatically. |
| The page does not open by itself | Enter `http://127.0.0.1:8765` in your browser. |
| Text cannot be selected | The PDF may be a scan. Use **그림·수식 선택** and draw a box. |

---

## Good to know

- Translations and explanations can be wrong. Check anything important against the paper.
- Everything you ask counts toward your own Claude usage. If Claude Code is set up with an API key, you are charged for it.
- Citations written as names, such as `(Kim et al., 2024)`, cannot be previewed.
- The numbered outlines on figures are placed by AI estimate and may be slightly off.
- Notes in exported PDFs are plain text, so complex equations can be hard to read there.
- Built and tested on Windows 11. A first-time install on a computer with neither Python nor Claude Code has not been tested yet.
- The macOS version has been tested only on Linux and with a Safari-type browser engine, not on a real Mac.

---

## License

This program is released under the [GNU AGPL 3.0](LICENSE). If you distribute a modified version or offer it as a service, you must release your changes under the same terms.

- [PyMuPDF](https://github.com/pymupdf/PyMuPDF) (AGPL 3.0): downloaded separately during installation.
- [KaTeX](https://github.com/KaTeX/KaTeX) 0.16.22 (MIT): included in `논문뷰어/lib`. [License text](논문뷰어/lib/KATEX_LICENSE.txt)

The paper in the screenshots is Kim et al., [OpenVLA: An Open-Source Vision-Language-Action Model](https://arxiv.org/abs/2406.09246) (2024), published under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The equation example is a document made for this manual. The screenshots add the viewer's translations, explanations, and color marks.

This is a personal project and is not affiliated with Anthropic. Claude and Claude Code are trademarks of Anthropic.
