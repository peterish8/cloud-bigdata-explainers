<p align="center">
  <img src="assets/hero-banner.svg" width="100%" alt="Cloud and Big Data, explained on a chalkboard">
</p>

Short video lessons for the semester 1 Cloud and Big Data course, drawn on a chalkboard and voiced in plain English. Each video takes one topic and explains it from zero, with no fluff and a few jokes along the way. Every video comes with an English `.srt` subtitle file.

## Download everything at once

One command downloads every episode into a tidy folder, with one subfolder per subject, and puts the English subtitles inside each video. Run the same command again later and it only downloads the episodes you don't have yet. Everything takes about 2 GB of space right now.

### Windows

1. Press the **Windows key**, type `PowerShell` and open **Windows PowerShell**.
2. Copy the line below, paste it into the blue window (**Ctrl+V** or right-click) and press **Enter**:

   ```powershell
   irm https://raw.githubusercontent.com/peterish8/cloud-bigdata-explainers/main/tools/download.ps1 | iex
   ```

3. Leave the window open until it says **Done**. Your videos are in your **Videos** folder, inside **cloud-bigdata-explainers**.

To save them somewhere else, for example your D: drive, use this line instead and change the folder inside the quotes:

```powershell
$env:CSE_VIDEOS_DIR = "D:\cloud-bigdata-explainers"; irm https://raw.githubusercontent.com/peterish8/cloud-bigdata-explainers/main/tools/download.ps1 | iex
```

### Mac

1. Press **Cmd+Space**, type `Terminal` and press **Enter**.
2. Copy the line below, paste it in (**Cmd+V**) and press **Enter**:

   ```bash
   curl -fsSL https://raw.githubusercontent.com/peterish8/cloud-bigdata-explainers/main/tools/download.sh | bash
   ```

3. Leave Terminal open until it says **Done**. Your videos are in your **Movies** folder, inside **cloud-bigdata-explainers**.

To save them somewhere else, put the folder in quotes at the end, like this:

```bash
curl -fsSL https://raw.githubusercontent.com/peterish8/cloud-bigdata-explainers/main/tools/download.sh | bash -s -- "$HOME/Desktop/cloud-bigdata-explainers"
```

### Linux

Open a terminal and run the same line as on a Mac. Your videos go to `~/Videos/cloud-bigdata-explainers`, and you can pick another folder the same way.

### Subtitles need ffmpeg

ffmpeg is a free tool that puts the subtitles inside each video. If you don't have it, the command tells you and still downloads everything, with each subtitle saved as a `.srt` file next to its video (VLC picks those up by itself). To get it:

- **Windows:** run `winget install --id Gyan.FFmpeg -e` in PowerShell, then close PowerShell and open it again.
- **Mac:** run `brew install ffmpeg` in Terminal. If it says `brew` isn't found, install Homebrew first from [brew.sh](https://brew.sh).
- **Linux:** run `sudo apt install ffmpeg` (Ubuntu or Debian) or `sudo dnf install ffmpeg` (Fedora).

Once ffmpeg is in, run the download command again. It moves the subtitles inside the videos you already have, without downloading them again.

### Getting new episodes later

Run the exact same command again whenever you like. It checks what's already in your folder, downloads only the new episodes (plus any that were re-uploaded with a fix) and leaves everything else alone. If you picked your own folder the first time, use the same folder again.

If the download stops halfway, because the internet dropped or you closed the window, just run it again. Half-finished files are thrown away and redone, and finished ones are kept.

### Turning on subtitles

- **VLC (any computer):** while the video plays, open **Subtitle > Sub Track** and choose **English**.
- **VLC on a phone:** tap the speech bubble icon and choose **English**.
- **Windows Media Player:** click the **CC** button at the bottom.
- **QuickTime on a Mac:** open **View > Subtitles** and choose **English**.

### Good to know

- Your folder ends up like this:

  ```
  cloud-bigdata-explainers/
  ├── GSoC 2027/
  │   └── gsoc-2027-for-beginners.mp4
  └── Semester 1/
      ├── DSA/
      │   ├── ep01-arrays-strings-big-o.mp4
      │   └── ... (11 episodes)
      ├── Frontend/
      │   ├── ep01-how-the-web-works.mp4
      │   └── ... (14 episodes)
      ├── Maths/
      │   ├── ep01-probability.mp4
      │   └── ... (13 episodes)
      └── Python/
          ├── ep01-setup-first-program-vscode-jupyter.mp4
          └── ... (12 episodes)
  ```

- To download one subject only, set `CSE_ONLY` first. On Windows: `$env:CSE_ONLY = "Python"; irm https://raw.githubusercontent.com/peterish8/cloud-bigdata-explainers/main/tools/download.ps1 | iex`. On Mac or Linux: `curl -fsSL https://raw.githubusercontent.com/peterish8/cloud-bigdata-explainers/main/tools/download.sh | CSE_ONLY=Python bash`.
- If it says GitHub's **rate limit** is used up, GitHub only allows 60 checks an hour from one internet connection (a busy college Wi-Fi can use that up). Wait a while and run it again.
- The command only downloads from this repo and only writes inside the folder it shows you. You can read exactly what it does in [`tools/download.ps1`](tools/download.ps1) and [`tools/download.sh`](tools/download.sh).

## How to watch

To watch one episode in the browser instead:

1. Open an episode from the tables below.
2. Press **View raw** or the download button. GitHub often won't play big videos in the page.
3. Subtitles live in each folder's `subtitles/` subfolder. Download the `.srt`, put it next to the video and open it in VLC or any player that loads subtitles.

## Python from Zero

Introduction to Computer Programming, from installing Python to object-oriented code.

| # | Episode | Length | Video | Subtitles |
|---|---|---|---|---|
| 1 | Python setup: your first program, VS Code and Jupyter | 11:07 | [Watch](sem1/Python/ep01-setup-first-program-vscode-jupyter.mp4) | [srt](sem1/Python/subtitles/ep01-setup-first-program-vscode-jupyter.srt) |
| 2 | Variables, data types and every Python operator | 10:45 | [Watch](sem1/Python/ep02-variables-types-operators.mp4) | [srt](sem1/Python/subtitles/ep02-variables-types-operators.srt) |
| 3 | if, elif, else and loops: making Python decide and repeat | 9:56 | [Watch](sem1/Python/ep03-decisions-loops.mp4) | [srt](sem1/Python/subtitles/ep03-decisions-loops.srt) |
| 4 | Functions: def, return, *args, **kwargs and lambda | 9:59 | [Watch](sem1/Python/ep04-functions.mp4) | [srt](sem1/Python/subtitles/ep04-functions.srt) |
| 5 | Lists and tuples: storing many values in order | 9:42 | [Watch](sem1/Python/ep05-lists-tuples.mp4) | [srt](sem1/Python/subtitles/ep05-lists-tuples.srt) |
| 6 | Sets and dictionaries: fast lookups in Python | 9:51 | [Watch](sem1/Python/ep06-sets-dicts.mp4) | [srt](sem1/Python/subtitles/ep06-sets-dicts.srt) |
| 7 | Files and exceptions: saving data and handling errors | 9:54 | [Watch](sem1/Python/ep07-files-exceptions.mp4) | [srt](sem1/Python/subtitles/ep07-files-exceptions.srt) |
| 8 | Modules, pip and Python's built-in libraries | 10:02 | [Watch](sem1/Python/ep08-modules-pip-libraries.mp4) | [srt](sem1/Python/subtitles/ep08-modules-pip-libraries.srt) |
| 9 | Git and GitHub from scratch: commit, push, branch and pull request | 9:45 | [Watch](sem1/Python/ep09-git-github.mp4) | [srt](sem1/Python/subtitles/ep09-git-github.srt) |
| 10 | Classes and objects: OOP part 1, with encapsulation | 10:08 | [Watch](sem1/Python/ep10-classes-objects.mp4) | [srt](sem1/Python/subtitles/ep10-classes-objects.srt) |
| 11 | Inheritance and polymorphism: OOP part 2 | 9:50 | [Watch](sem1/Python/ep11-inheritance-polymorphism.mp4) | [srt](sem1/Python/subtitles/ep11-inheritance-polymorphism.srt) |
| 12 | Magic methods, operator overloading and abstract classes: OOP part 3 | 9:59 | [Watch](sem1/Python/ep12-magic-methods-abc.mp4) | [srt](sem1/Python/subtitles/ep12-magic-methods-abc.srt) |

## Frontend from Zero

HTML, CSS and JavaScript, from how the web works to talking to real APIs.

| # | Episode | Length | Video | Subtitles |
|---|---|---|---|---|
| 1 | How the web works, and setting up VS Code like a pro | 9:17 | [Watch](sem1/Frontend/ep01-how-the-web-works.mp4) | [srt](sem1/Frontend/subtitles/ep01-how-the-web-works.srt) |
| 2 | HTML5 essentials: semantic tags, forms, tables, media and accessibility | 10:13 | [Watch](sem1/Frontend/ep02-html5-essentials.mp4) | [srt](sem1/Frontend/subtitles/ep02-html5-essentials.srt) |
| 3 | CSS3 fundamentals: selectors, the box model, position and units | 9:58 | [Watch](sem1/Frontend/ep03-css-fundamentals.mp4) | [srt](sem1/Frontend/subtitles/ep03-css-fundamentals.srt) |
| 4 | Flexbox and Grid: modern CSS layouts | 9:57 | [Watch](sem1/Frontend/ep04-flexbox-grid.mp4) | [srt](sem1/Frontend/subtitles/ep04-flexbox-grid.srt) |
| 5 | Responsive design and CSS animations | 10:00 | [Watch](sem1/Frontend/ep05-responsive-animations.mp4) | [srt](sem1/Frontend/subtitles/ep05-responsive-animations.srt) |
| 6 | Bootstrap 5 in 10 minutes: grid, utilities and components | 9:57 | [Watch](sem1/Frontend/ep06-bootstrap.mp4) | [srt](sem1/Frontend/subtitles/ep06-bootstrap.srt) |
| 7 | JavaScript basics: variables, types, coercion and loops | 9:52 | [Watch](sem1/Frontend/ep07-js-basics.mp4) | [srt](sem1/Frontend/subtitles/ep07-js-basics.srt) |
| 8 | JavaScript functions, scope and closures | 9:40 | [Watch](sem1/Frontend/ep08-functions-closures.mp4) | [srt](sem1/Frontend/subtitles/ep08-functions-closures.srt) |
| 9 | Arrays, objects and error handling in JavaScript | 10:04 | [Watch](sem1/Frontend/ep09-arrays-objects-errors.mp4) | [srt](sem1/Frontend/subtitles/ep09-arrays-objects-errors.srt) |
| 10 | The DOM and events: make a page react | 9:25 | [Watch](sem1/Frontend/ep10-dom-events.mp4) | [srt](sem1/Frontend/subtitles/ep10-dom-events.srt) |
| 11 | Forms, validation and browser storage | 9:53 | [Watch](sem1/Frontend/ep11-forms-storage.mp4) | [srt](sem1/Frontend/subtitles/ep11-forms-storage.srt) |
| 12 | The event loop, callbacks and promises | 9:08 | [Watch](sem1/Frontend/ep12-event-loop.mp4) | [srt](sem1/Frontend/subtitles/ep12-event-loop.srt) |
| 13 | async/await and fetch: talking to real APIs | 9:29 | [Watch](sem1/Frontend/ep13-async-fetch.mp4) | [srt](sem1/Frontend/subtitles/ep13-async-fetch.srt) |
| 14 | Modules, npm, Vite and making your site fast | 9:22 | [Watch](sem1/Frontend/ep14-modules-vite-speed.mp4) | [srt](sem1/Frontend/subtitles/ep14-modules-vite-speed.srt) |

## Maths for Big Data

Mathematics for Cloud and Big Data 1: probability, vectors and matrices, eigenvectors and PCA, derivatives and gradient descent, and graphs, each from zero with hands-on NumPy steps.

| # | Episode | Length | Video | Subtitles |
|---|---|---|---|---|
| 1 | Probability from zero: events, conditional probability and Bayes | 7:00 | [Watch](sem1/Maths/ep01-probability.mp4) | [srt](sem1/Maths/subtitles/ep01-probability.srt) |
| 2 | Random variables: PMF, PDF and CDF without the fear | 6:29 | [Watch](sem1/Maths/ep02-random-variables.mp4) | [srt](sem1/Maths/subtitles/ep02-random-variables.srt) |
| 3 | Vectors: arrows, dot product, cross product and distance | 6:37 | [Watch](sem1/Maths/ep03-vectors.mp4) | [srt](sem1/Maths/subtitles/ep03-vectors.srt) |
| 4 | Matrices: types and operations made simple | 6:01 | [Watch](sem1/Maths/ep04-matrices.mp4) | [srt](sem1/Maths/subtitles/ep04-matrices.srt) |
| 5 | Determinants, rank and Gaussian elimination | 5:47 | [Watch](sem1/Maths/ep05-determinants.mp4) | [srt](sem1/Maths/subtitles/ep05-determinants.srt) |
| 6 | Eigenvalues and eigenvectors: the arrows that don't turn | 6:51 | [Watch](sem1/Maths/ep06-eigen.mp4) | [srt](sem1/Maths/subtitles/ep06-eigen.srt) |
| 7 | Covariance, PCA and SVD: squeezing big data | 6:35 | [Watch](sem1/Maths/ep07-pca-svd.mp4) | [srt](sem1/Maths/subtitles/ep07-pca-svd.srt) |
| 8 | Limits and derivatives: the maths of change | 6:54 | [Watch](sem1/Maths/ep08-derivatives.mp4) | [srt](sem1/Maths/subtitles/ep08-derivatives.srt) |
| 9 | Maxima, minima, partial derivatives and gradients | 5:25 | [Watch](sem1/Maths/ep09-max-min-gradient.mp4) | [srt](sem1/Maths/subtitles/ep09-max-min-gradient.srt) |
| 10 | Gradient descent: how machines learn by walking downhill | 5:59 | [Watch](sem1/Maths/ep10-gradient-descent.mp4) | [srt](sem1/Maths/subtitles/ep10-gradient-descent.srt) |
| 11 | Graphs 101: nodes, edges, types, matrices and trees | 5:39 | [Watch](sem1/Maths/ep11-graphs.mp4) | [srt](sem1/Maths/subtitles/ep11-graphs.srt) |
| 12 | BFS and DFS: two ways to explore any graph | 4:48 | [Watch](sem1/Maths/ep12-bfs-dfs.mp4) | [srt](sem1/Maths/subtitles/ep12-bfs-dfs.srt) |
| 13 | Shortest paths and spanning trees: Dijkstra, Kruskal and Prim | 5:21 | [Watch](sem1/Maths/ep13-shortest-paths-mst.mp4) | [srt](sem1/Maths/subtitles/ep13-shortest-paths-mst.srt) |

## DSA Made Simple

Problem Solving with Data Structures, from Big O to recursion trees: arrays, strings, hashing, sorting, searching, linked lists and recursion, each from zero with hands-on Python steps.

| # | Episode | Length | Video | Subtitles |
|---|---|---|---|---|
| 1 | Arrays, strings and Big-O: how fast is your code? | 6:35 | [Watch](sem1/DSA/ep01-arrays-strings-big-o.mp4) | [srt](sem1/DSA/subtitles/ep01-arrays-strings-big-o.srt) |
| 2 | Five array patterns: prefix sum, Kadane, two pointers, sliding window, frequency map | 5:57 | [Watch](sem1/DSA/ep02-array-patterns.mp4) | [srt](sem1/DSA/subtitles/ep02-array-patterns.srt) |
| 3 | String problems: reverse, palindromes, anagrams, substrings and matching | 5:18 | [Watch](sem1/DSA/ep03-string-problems.mp4) | [srt](sem1/DSA/subtitles/ep03-string-problems.srt) |
| 4 | Hashing: why dictionaries are so fast | 5:13 | [Watch](sem1/DSA/ep04-hashing.mp4) | [srt](sem1/DSA/subtitles/ep04-hashing.srt) |
| 5 | Math for DSA: GCD, primes, the sieve and modular arithmetic | 6:28 | [Watch](sem1/DSA/ep05-math-for-dsa.mp4) | [srt](sem1/DSA/subtitles/ep05-math-for-dsa.srt) |
| 6 | Bubble, selection and insertion sort, compared | 5:24 | [Watch](sem1/DSA/ep06-basic-sorts.mp4) | [srt](sem1/DSA/subtitles/ep06-basic-sorts.srt) |
| 7 | Linear and binary search, including rotated arrays | 6:19 | [Watch](sem1/DSA/ep07-linear-binary-search.mp4) | [srt](sem1/DSA/subtitles/ep07-linear-binary-search.srt) |
| 8 | Linked lists: singly, doubly and circular | 5:07 | [Watch](sem1/DSA/ep08-linked-lists.mp4) | [srt](sem1/DSA/subtitles/ep08-linked-lists.srt) |
| 9 | Linked list patterns: Floyd's cycle detection and four classic problems | 6:02 | [Watch](sem1/DSA/ep09-linked-list-patterns.mp4) | [srt](sem1/DSA/subtitles/ep09-linked-list-patterns.srt) |
| 10 | Recursion and the call stack, traced step by step | 5:46 | [Watch](sem1/DSA/ep10-recursion-call-stack.mp4) | [srt](sem1/DSA/subtitles/ep10-recursion-call-stack.srt) |
| 11 | Fibonacci and the power set: thinking in recursion trees | 5:48 | [Watch](sem1/DSA/ep11-fibonacci-power-set.mp4) | [srt](sem1/DSA/subtitles/ep11-fibonacci-power-set.srt) |

## GSoC 2027

A beginner's guide to Google Summer of Code 2027: what it is, how to pick an organisation, and how to land your first contribution.

| # | Title | Length | Video | Subtitles |
|---|---|---|---|---|
| 1 | GSoC 2027 for beginners: open source, orgs, your first PR, and a real look inside Zulip | 18:25 | [Watch](gsoc-2027/gsoc-2027-for-beginners.mp4) | [srt](gsoc-2027/subtitles/gsoc-2027-for-beginners.srt) |

### Starter kit

Read these in order. Every date and rule links to the official GSoC site, so check it before each step.

- [Start here: the GSoC 2027 checklist](gsoc-2027/starter-kit/00-start-here-gsoc-2027-checklist.md)
- [Official links](gsoc-2027/starter-kit/01-official-links.md)
- [Zulip walkthrough](gsoc-2027/starter-kit/02-zulip-walkthrough.md)
- [Proposal template](gsoc-2027/starter-kit/03-proposal-template.md)
- [Git cheat sheet](gsoc-2027/starter-kit/04-git-cheat-sheet.md)
- [Using AI responsibly](gsoc-2027/starter-kit/05-using-ai-responsibly.md)

## Folder layout

```
assets/          banner and other images for this page
sem1/
├── Python/      Python from Zero
│   └── subtitles/
├── Frontend/    Frontend from Zero
│   └── subtitles/
├── Maths/       Maths for Big Data
│   └── subtitles/
└── DSA/         DSA Made Simple
    └── subtitles/
gsoc-2027/       GSoC 2027 guide
├── subtitles/
└── starter-kit/ checklist, links, proposal template and more
```

Each episode is a 1080p `.mp4`, with its `.srt` of the same name in the `subtitles/` folder beside it. New episodes land here as soon as they're rendered.
