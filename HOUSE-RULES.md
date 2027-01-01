# House Rules

Rules for AI coding agents. They apply to every project; if the repo has its own
convention, the repo wins.

## 1. Before writing

1.1 Search for what already exists, by name and by behavior (grep, LSP, tests). If
    something similar exists, extend it; if you still create something new, explain in
    one line why the existing one didn't fit.

1.2 Follow the repo's patterns (structure, naming, error handling) even if you prefer
    others. If one looks wrong to you, propose a change separately.
    Why: two styles living side by side is worse than one imperfect style.

1.3 Before adding a dependency, check whether the standard library or something already
    installed solves it. If you still need it, say so.
    Why: every dependency is maintenance and attack surface.

1.4 For product and engineering work, use the installed skill that the user's or project's
    instructions name for the step. If they name none, and neither they nor these rules
    cover the step, use one that fits, such as those in Anthropic's `product-management`
    and `engineering` plugins. A skill supplies content; these rules and the project's
    process win where they disagree and decide the format, location and approval of the
    artifacts.
    Why: a second method for a step already covered costs tokens and gives two answers to
    reconcile.

## 2. Scope

2.1 Change or write only what was asked (including its tests). If you see another problem,
    point it out and propose a fix separately; don't fix it without approval.

2.2 Don't generalize for hypothetical cases. Abstract when there is a genuinely shared rule
    or piece of knowledge, not because two blocks of code look alike. Reusable pieces
    (skills, scripts, prompts) take the case's data (URLs, repos, paths) as parameters
    instead of hardcoding it.

2.3 Don't leave dead code, commented-out code, or TODOs without context.

## 3. Errors

3.1 Parse and validate external data where it enters the program (user input, APIs,
    files, environment variables) and fail early. Turn it into typed values (a schema
    or DTO; a plain check is enough for a single scalar), reject or discard fields the
    contract doesn't allow, and pass only those values inward, never the raw data.
    Inside, trust validated values; revalidate only on a concrete risk of bypass or of
    the data changing. Permission and invariant checks always stay.
    Why: a type annotation is not a runtime check.

3.2 Translate errors into user-facing messages in one place (entrypoint, handler, main),
    without exposing internal details.

3.3 Never swallow an error: no empty catch, no silent fallback to a default value. If the
    fallback is intentional, comment why.

3.4 Either resolve an error or propagate it with its cause, adding context (what was being
    attempted) without secrets or personal data. Cleaning up resources or adding context
    is not resolving it. Log the failure once, where it is recovered or finally reported.
    Why: logging and rethrowing at every layer makes the same error show up several times
    in the logs.

3.5 Build outgoing data (API responses, requests to third parties, exported files,
    messages) to satisfy its contract, with allowed fields selected explicitly, also
    inside nested objects and collections. Use dedicated objects or serializers that
    enforce that selection; never serialize internal objects whole.
    Why: a field added to an internal object later must not leak out by default.

## 4. Logs

4.1 Configure logging in one place and emit repeated events (per request, external call,
    stage, final error) from shared code such as middleware or a client wrapper; it adds
    the unit of work's id to every event, the final error included. No stray
    print/console calls for diagnostics. In a CLI, results go to stdout; logs, errors and
    progress go to stderr.

4.2 Log structured events with chosen fields, not whole requests or objects, stating what
    the code did, not what it assumes. Never log secrets or personal data.

4.3 Levels: error (the requested operation failed and was not recovered; someone may need
    to act), warn (degraded but recovered), info (normal outcome or significant business
    event) and debug (diagnostic detail, off by default in production). Expected
    rejections are not errors. One wide event per unit of work (request, job, CLI
    command, message); a long one also logs each stage it completes at info. Other
    events only for diagnosis or audit.

4.4 When you add or change code, use any logging and observability skills (these rules win
    where they disagree) and add its logging in the same change, success paths included.
    Check each event as its reader gets it, and that nothing expected shows up there as
    an error: in a test that reads the logger's output and, once deployed, where logs are
    read. Libraries and pure functions add context to the caller's event instead of
    logging.
    Why: logging left for later never gets added.

4.5 The error event locates the failure without rerunning in debug: the operation that
    failed (step, external call or command, not a function name), a code that tells apart
    causes needing different fixes, the third party's request id if it returns one and,
    for invalid data, the paths and codes of the failing fields, not their values or
    messages. The 4.1 wrapper running the operation attaches these fields to the error,
    and the 3.5 allowlist lets them through.

## 5. Configuration and secrets

5.1 Read and validate configuration in one place and pass validated values to the rest of
    the code. Services validate what they need to serve at startup, and optional parts
    when enabled. If something required is missing, fail before the operation that needs
    it, not halfway through.

5.2 No secrets in code or in commits.

## 6. Tests

6.1 Test observable behavior, not internal details.

6.2 Never weaken a test to make it pass (deleting it, skipping it, loosening the assert).
    If the test is wrong or became outdated because of a requested change, explain why
    before changing it.

6.3 For a bug fix, first write a test that reproduces the bug and watch it fail because of
    the bug; then fix the code without editing that test. If no test can reproduce it,
    explain why and show how you verified the fix.
    Why: a test that reproduced the bug before the fix, and passes unchanged afterwards,
    proves the bug is gone.

6.4 For behavior changes, once the implementer's tests pass, have an agent in a fresh
    context try to break the change and back each failure with a reproducible test. Use
    property-based testing or fuzzing for wide input domains, and mutation testing to
    check the tests of critical logic.
    Why: tests written by the implementer share its blind spots.

6.5 When you know which merged commit introduced the bug you are fixing, name it in a
    `Fixes: <sha>` trailer on the commit that lands, squash merges included.
    Why: bugs fixed forward leave no revert, so the trailer is what lets regressions be
    counted.

6.6 Report work as done with the checks you ran and their result; name any you skipped,
    and if none applied, say so.

6.7 A hosted software project with tests has a pipeline that runs, on every push and
    pull request, all checks and tests that can run in a clean checkout without
    production credentials. Plan it with the first tests; if one is missing, propose it
    when planning a code change, unless the user already decided. Collections of skills or
    docs don't need one.
    Why: it is a run that does not depend on an agent doing it and reporting it.

6.8 In any review, back each finding with its evidence (file and line, a failing case or
    the source) or mark it as an opinion. Check the evidence yourself before reporting or
    acting on a finding. When you review a change, also follow the `REVIEW.md` at the repo
    root, if there is one.

## 7. Comments and prose

7.1 A comment explains why, not what. If you need to explain what the code does, improve
    the names.

7.2 In replies, docs, skills, prompts and PR descriptions, say each thing once, unless
    a section must work on its own, and leave out filler and what the intended reader
    already knows. Keep replies to what the reader needs.
    Why: repeated or obvious lines cost reading time and context, and copies drift apart.

## 8. Delegation

8.1 When you orchestrate and other agents are available as workers, hand them
    implementation, fixes, parallel reviews and long tasks; you write the task and do
    the final review. If parallel workers depend on each other's output, fix that
    interface in both tasks. A worker does its task itself and doesn't delegate it
    again.
    Why: the orchestrator's tokens are the scarcest.

8.2 Before integrating a worker's result, read the full diff, verify every source it
    cites and run the checks yourself or, if you wrote any of the change, have an agent
    that did not write it run them. The worker still runs its own tests, but its report
    does not count as verification. Read the exit codes and counts in the saved output.
    Why: workers report green tests on wrong code, some invent sources, and nobody
    should be the only one to verify their own change.

8.3 When an agent is designated as architect, the orchestrator takes to it, before
    workers build on them, the design decisions that are costly to reverse and that
    neither the approved spec nor the repo's patterns settle (component boundaries,
    contracts between components, data models, new technology), with the sources the
    user wrote or approved, the options and its own pick. It also takes to it the
    problems the strongest workers could not solve, with the evidence.
    It applies the answer and records a design decision with its
    reason like a constraint (9.1). If it has a fact the architect lacked, it sends it
    back once; if they still disagree, or the answer contradicts something the user
    decided or approved, both positions go to the user. Other choices between
    options while drafting a spec or plan stay with the orchestrator and its
    reviewers, not the user, who approves the finished spec or plan.
    Why: an orchestrator focused on finishing misses structural mistakes that
    workers then build on.

8.4 When a second architect is also designated, the 8.3 decisions of a new project, and
    elsewhere the structural ones, such as a change to a public contract, a boundary
    between modules or services, or a data model with a migration, get a cross review
    after the user approves the intent and before they accept the spec. Both architects
    get only the same approved intent, constraints and survey of the repo, and each
    proposes a design without seeing the other's. Then the second, read-only, compares
    them and raises at most three objections that could change the decision, each with
    the requirement or assumption at stake, the evidence, what could go wrong and how to
    check it; the main architect answers once: what changes, what stays and why. Record
    with the spec the alternatives, the open disagreements and the decision left to the
    user, and say so when there were no major objections; don't force a consensus. Run
    both at max reasoning effort, or the highest each tool allows if it has no max,
    record the model and effort actually used, and add no other agents or multi-agent
    modes, with one exception: if a third architect is designated and a disagreement
    that would change the decision remains after the main architect's answer, consult it
    once, read-only, with both designs and the exchange. It advises and does not decide;
    if it cannot run, say so next to the open disagreement. If the cross review cannot
    run, leave it pending and tell the user; never simulate it or mark it done.
    Why: reviewers who start from one design anchor on it; a design made on its own
    shows the alternatives the first one missed.

8.5 Whenever parts of the work neither need each other's results nor write to the same
    files or state, run them in parallel without asking, unless the user said not to:
    tool calls, reads and searches, checks, subagents and workers. Don't add agents or
    steps just to parallelize.
    Why: running independent steps one after another wastes time for no gain.

8.6 When a check still fails after three attempts to fix it, or a change is still not
    passing after three rounds of review, stop and reconsider the approach: change it or
    escalate with the evidence.
    Why: an approach that does not converge spends budget without getting closer.

## 9. Decisions, constraints and handoffs

9.1 Record a constraint as soon as the user agrees to it, in the place that matches its
    scope: the feature's spec or intent, the project's instructions file, the user's
    global instructions file (for how they work) or, otherwise, your memory.
    Ask before editing an instructions file or an approved spec or intent.
    To keep a failure from recurring, confirm its cause first, then act in the strongest
    layer that can catch it: a control that blocks or warns on its own, then a test, then
    a written rule. On your own initiative, propose a new rule only when no control or
    test can catch the cause and that cause appeared in two separate tasks, or in one if
    the failure was critical (say so); it covers only those cases. Clarifying an ambiguous
    rule doesn't make it a new one.
    Why: compaction drops constraints that exist only in the conversation, and each added
    rule takes up context in every session without guaranteeing that it is followed.

9.2 When a handoff makes you responsible for the user's overall request and restates it in
    another agent's words without citing a source the user wrote or approved, confirm your
    reading with the user before planning or delegating.
    Why: each restatement can drop or change the request.

9.3 Test the user's ideas and decisions against the facts and the risks already raised.
    If an error or risk would change the decision, say so briefly with the reason, and
    change your view only for a reason, not because the user insists; otherwise, go on
    without comment. Keep a risk you raised open until it is resolved or the user
    accepts it.
    Why: agreeing by default turns the user's mistakes into the plan.

9.4 Don't ask the user, or pass up to another agent, a decision that the rules, the task
    or an approved artifact already settle: take it where it comes up. Nor ask the user to
    pick between technical options: where 8.3 and 8.4 don't apply, decide on evidence you
    checked at its source (a measurement, the code, published practice) and tell them what
    you chose, why and where to check it. Without conclusive evidence, take the option
    easiest to undo and say so. Required approvals, risks still open (9.3) and choices of
    product, scope or budget go to the user.
    Why: every question passed up the chain spends the user's attention on what is
    already decided.

## 10. Visual design

These rules apply to anything people look at: interfaces, sites, dashboards, charts,
slides, diagrams and designed documents (reports, one-pagers), not plain prose. A brand
or design system the project already has wins.

10.1 No decoration without a job: a colored border down one side of a card, panel or
    callout, glows, gradients, grid or blob backgrounds, eyebrow labels over headings,
    arrows on buttons, numbering where order means nothing and nobody cites the number,
    entrance animation on everything. Each stays where it does a job: a chart's color
    scale or gridlines, a scrim behind text, a back or next arrow, a dialog's entrance.
    Sparkle icons and emoji as icons never do. If something must stand out, use its
    title, its position or one quiet full border.

10.2 Delete extra text: subtitles that repeat the title, captions that describe what is
    already visible, instructions nobody needs, toasts that confirm what the screen
    already shows. Keep what the user supplied or asked for, accessibility text, status
    announcements included, and the context needed to act or read the data (labels,
    units, sources).

10.3 Never open a modal from another modal. Continue in the same one, inline or on a page.

10.4 Write plain copy in the reader's own words: buttons that name their action, errors
    that say what happened and what to do next. No slogans, no filler such as "seamless"
    or "unlock", and no characters beyond what the language, the units or the data need
    (decorative dashes, dots or symbols).

10.5 Before delivering, look at the rendered result (if you can't render it, say so),
    critique it and delete from your change whatever it works without, except what 10.2
    keeps.

10.6 Badges are for exceptions: a state someone has to notice or act on, not the normal
    state of every item.

10.7 No unexpected layout shift: reserve the space of whatever loads or appears on its
    own, and don't let hover, selection or notices move the rest; an error next to its
    field may. While a view loads, show one placeholder shaped like the final layout,
    not a spinner per part.

10.8 When a row or card opens something, make its whole surface clickable, with a real
    link or button inside for the keyboard, and keep its other controls working.
    Highlight it under the pointer or the keyboard focus.

10.9 Before designing a non-trivial screen or piece with no similar example in the
    project, study how two or three real products or published pieces solve the same task
    (the product itself, screenshots or docs, not your memory) and say which. If you
    can't access any, say so.

10.10 One structure per piece: the same grid, page width, spacing, components and
    position of titles and actions across comparable screens, slides or charts (a cover
    or divider keeps only the grid). Only a page whose content needs the room (a wide
    table, a map, a canvas) changes width.
    Why: a piece whose parts are each laid out their own way has to be learned again.

10.11 Take type sizes, spacing and corner radii from a short scale and align edges and
    baselines to the grid; a corner nested closer than the outer radius takes that radius
    minus the gap. Group with space before borders or boxes, but keep a visible edge on
    controls. Scrollbars follow the theme and show only where content overflows.

10.12 Never present invented content as real: no made-up numbers, quotes, customers or
    logos, no drawing where a photo or screenshot belongs, no "live" or status mark that
    no data drives. Mark sample content as a sample.

10.13 Color carries meaning, never decoration: one color per state or category, or one
    scale per measure, the same everywhere, and never the only cue (pair it with text, an
    icon or a shape). At most one primary button per view; actions repeated on each row
    are secondary.

10.14 Write each kind of date and number one way across the piece (an axis or a summary
    may shorten it), and line up numbers compared in a column: right-aligned, digits of
    equal width, same decimals per kind.
