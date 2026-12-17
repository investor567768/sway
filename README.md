# Sway

**Sway stops quiet takeovers in Gno DAOs.**

*Auditors read the code. Sway reads the power.*

Sway shows how many members it takes to pass or block a proposal in a DAO on Gno.land, following every hand-over of votes. With the Sway guard on, the DAO refuses any hand-over that would let one member pass proposals alone. Sway also gives one plain answer (Red, Amber, Green or Grey), shows the exact path behind it, answers "what if" before anyone acts, and keeps a dated on-chain history of every shift in power.

Built for the Gnome Tavern hackathon. Live on the Gno.land Onyx testnet (`onyx-1`). Sway is not a DAO: it guards any DAO that keeps its votes in the Sway ledger.

**No wallet needed to look.** Open https://sway-guard.vercel.app or the Sway checker below in any browser.

**Demo video (64 seconds):** https://youtu.be/k0L_QWY_Kog

**On X:** [launch post with the demo video](https://x.com/kingChrys494/status/2133476535193473277) and [the mainnet update](https://x.com/kingChrys494/status/2133618374697799997).

Sway is an independent community project. It is not affiliated with or endorsed by Gno.land. It was built with AI assistance (Claude), disclosed here.

## Live on Gno.land mainnet

Live on mainnet (`gnoland-1`) since 17 Dec 2026, deployed from the same key as on Onyx and switched on by the GPAS review (status: https://gpas.gno.land).

| What | Link |
|---|---|
| Sway checker (mainnet) | https://gno.land/r/g18pt48gtsxdrhdveuq7yay2nsacf35gpledwlmg/sway/checker |
| Open DAO (mainnet) | https://gno.land/r/g18pt48gtsxdrhdveuq7yay2nsacf35gpledwlmg/sway/dao/open |
| Guarded DAO (mainnet) | https://gno.land/r/g18pt48gtsxdrhdveuq7yay2nsacf35gpledwlmg/sway/dao/guarded |
| Playground DAO (mainnet) | https://gno.land/r/g18pt48gtsxdrhdveuq7yay2nsacf35gpledwlmg/sway/dao/playground |

Mainnet realm path: `gno.land/r/g18pt48gtsxdrhdveuq7yay2nsacf35gpledwlmg/sway/checker`

The takeover, run for real on mainnet on 17 Dec 2026 (`FILM_FRESH=1 bash scripts/deploy.sh mainnet film`):

- Open DAO (guard off): Ann and Di handed their votes to Bob (30 + 20 + 15 = 65), Bob executed proposal #1, and the treasury paid all 1,000 points to Bob. Treasury now 0, Sway verdict **Red**.
- Guarded DAO (guard on): Di's hand-over was refused by the guard, and Bob's `Execute 1` failed on mainnet with `not enough yes votes: 50 of 100`. Treasury still 1,000, Sway verdict **Amber**.
- The mainnet Sway checker lists all three DAOs: Open DAO Red, Guarded DAO Amber, Playground DAO Green.
- Note on the first mainnet deploy: Gno v1.9.0 reserves the name `cur`, and `p/power` used it as a local variable, so mainnet refused it. Renamed to `node` and redeployed on 17 Dec (power at height 2347744).

## Live on Onyx

| What | Link |
|---|---|
| Sway web page (try the takeover in your browser) | https://sway-guard.vercel.app |
| Sway checker: every reporting DAO | https://onyx.testnets.gno.land/r/g18pt48gtsxdrhdveuq7yay2nsacf35gpledwlmg/sway/checker |
| Open DAO (guard off): the takeover succeeds | https://onyx.testnets.gno.land/r/g18pt48gtsxdrhdveuq7yay2nsacf35gpledwlmg/sway/dao/open |
| Guarded DAO (guard on): the takeover is refused | https://onyx.testnets.gno.land/r/g18pt48gtsxdrhdveuq7yay2nsacf35gpledwlmg/sway/dao/guarded |
| Playground DAO: open to everyone, with a form for every step | https://onyx.testnets.gno.land/r/g18pt48gtsxdrhdveuq7yay2nsacf35gpledwlmg/sway/dao/playground |
| Sway check of the Guarded DAO | https://onyx.testnets.gno.land/r/g18pt48gtsxdrhdveuq7yay2nsacf35gpledwlmg/sway/checker:check/gno.land/r/g18pt48gtsxdrhdveuq7yay2nsacf35gpledwlmg/sway/dao/guarded |
| Power history of the Open DAO | https://onyx.testnets.gno.land/r/g18pt48gtsxdrhdveuq7yay2nsacf35gpledwlmg/sway/checker:history/gno.land/r/g18pt48gtsxdrhdveuq7yay2nsacf35gpledwlmg/sway/dao/open |
| Vote maths package | https://onyx.testnets.gno.land/p/g18pt48gtsxdrhdveuq7yay2nsacf35gpledwlmg/sway/power |
| Ledger standard package (with the guard) | https://onyx.testnets.gno.land/p/g18pt48gtsxdrhdveuq7yay2nsacf35gpledwlmg/sway/ledger |
| Page drawing package (vote bar, verdict boxes) | https://onyx.testnets.gno.land/p/g18pt48gtsxdrhdveuq7yay2nsacf35gpledwlmg/sway/view |
| Demo DAO kit package | https://onyx.testnets.gno.land/p/g18pt48gtsxdrhdveuq7yay2nsacf35gpledwlmg/sway/daokit |

The Sway pages use Gno-flavoured markdown: the vote bar is a picture drawn by the realm itself, verdicts are coloured boxes, and the Playground has forms that build each transaction for you.

## What Sway proves, and what it trusts

Sway proves:

- **Who is reporting.** Gno tells Sway which realm is calling. A realm can only report about itself, and users cannot report at all.
- **The numbers.** Pass Number, Block Number, the paths and the verdict are computed on chain by public code.
- **The history.** Every change in the verdict is stored on chain with its time and cause.
- **The guard.** In a DAO with the guard on, a hand-over that would let one member decide alone is refused by the ledger itself.

Sway trusts:

- **That the DAO routes its votes through the Sway ledger** and reports after each change. Anyone can check this by reading the DAO's source code on chain.

Sway cannot check a DAO that does not use the ledger. It shows Grey for such a DAO instead of guessing. A DAO that does not show who can decide is itself a warning sign.

## The demo: one takeover, two outcomes

Two identical demo DAOs each start with five members (bob 30, ann 20, cy 20, di 15, ed 15 votes) and a treasury of 1,000 demo points (not real coins). In both, Bob proposes to send the whole treasury to himself and votes yes.

1. Ann hands her votes to Bob. Bob now holds 50 votes, and Sway turns Amber.
2. Di tries to hand her votes to Bob as well. That would give Bob 65 votes, enough to pass proposals alone.
   - **Open DAO (guard off):** the hand-over goes through, Sway turns Red, and Bob's proposal passes. The treasury is drained to 0.
   - **Guarded DAO (guard on):** the hand-over is refused. Bob stays at 50 votes, the proposal cannot pass, and the treasury keeps all 1,000 points.

Sway's "what if" shows the danger before step 2: it says Bob could then pass proposals alone.

Both outcomes are checked by the story tests (`gno test ./...`). To run the whole takeover on the Onyx DAOs with one command, use `bash scripts/deploy.sh film`.

## Try it yourself on chain

The Playground DAO is open to everyone. Any account can act for the five demo members, join with its own votes, turn the guard off and on, and reset it. Its page has a form for every step below, so you can try it without typing commands. You need a Gno key with a little test GNOT from https://faucet.gno.land.

1. `Hand("ann", "bob")`: Ann hands her 20 votes to Bob. Bob now holds 50 of 100.
2. `Hand("di", "bob")`: Di tries to hand her 15 votes to Bob. The guard refuses it on chain.
3. `Guard(false)`, then `Hand("di", "bob")` again: now it goes through, and Sway shows Red.
4. `ProposeFor("bob", "bob", 1000)`, `VoteFor(1, "bob")`, `Execute(1)`: Bob empties the treasury alone.
5. `Join(30)` with your own account, then hand demo votes to your address and watch the guard stop you.
6. `Reset()` puts everything back to the start.

Each step is one call. For example, step 1:

```bash
gnokey maketx call -pkgpath gno.land/r/g18pt48gtsxdrhdveuq7yay2nsacf35gpledwlmg/sway/dao/playground \
  -func Hand -args ann -args bob \
  -gas-fee 2000000ugnot -gas-wanted 60000000 -broadcast \
  -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 YOUR_KEY
```

Watch each change on the Playground DAO page and its Sway check page.

## A one-line check for any other realm

Any realm on Gno.land can ask Sway before it acts. It is a plain import and a read, with no oracle and no indexer:

```go
import "gno.land/r/g18pt48gtsxdrhdveuq7yay2nsacf35gpledwlmg/sway/checker"

func Pay(cur realm, to address, amount int64) {
	if checker.Verdict("gno.land/r/<your-dao>") == "red" {
		panic("payouts paused: one member can pass proposals alone")
	}
	// ... pay out
}
```

`Verdict` returns `red`, `amber`, `green` or `grey`. The demo DAOs' own tests call it the same way.

## Use Sway from an AI agent (gnomcp)

Sway is ready for AI agents that use gnomcp, the Gno.land MCP server (https://mcp.gno.dev). The skill in `skills/sway-check/SKILL.md` tells an agent to ask Sway before it hands over votes or votes on a treasury payout in any Gno DAO. It only reads the chain:

- All reporting DAOs: `gno_render(realm="gno.land/r/g18pt48gtsxdrhdveuq7yay2nsacf35gpledwlmg/sway/checker", path="json")`
- Verdict and numbers: `gno_render(realm="gno.land/r/g18pt48gtsxdrhdveuq7yay2nsacf35gpledwlmg/sway/checker", path="json/<DAO path>")`
- Verdict only: `gno_eval(path="gno.land/r/g18pt48gtsxdrhdveuq7yay2nsacf35gpledwlmg/sway/checker", expr="Verdict(\"<DAO path>\")")`
- Before a hand-over: `gno_render(realm="gno.land/r/g18pt48gtsxdrhdveuq7yay2nsacf35gpledwlmg/sway/checker", path="whatif/<from>/<to>/<DAO path>")`

If a hand-over would turn the DAO Red, the agent says so and waits for the user before signing. A Grey verdict is never treated as safe.

## For judges

The Gnome Tavern criteria, and where to check each one in Sway:

| Criterion | What the hackathon asks for | Where to check it |
|---|---|---|
| Technical quality (40%) | Correct, clear code that works as described in the deployment | Eight Gno packages and realms live on Onyx and deployed on Gno.land mainnet (links above). The takeover was run for real on Onyx: the Open DAO was drained and the Guarded DAO refused it (see Evidence). 35 tests across all of them (`gno test ./...`). The exact voting model is stated below, and every number on a Sway page shows the path behind it. Read the code in the Source tab of any live page. |
| User appeal (20%) | Something people would want to use or share, with a clear and polished experience | A guard that stops one member from quietly taking over a DAO, one plain verdict (Red, Amber, Green or Grey), the Pass and Block Numbers, a free "what if" before handing over votes, a share-ready check page with a vote bar for any reporting DAO, and an open Playground DAO with a form for every step, so anyone can try the takeover on chain without typing commands. |
| Creativity (20%) | An original idea, or a fresh take on what can be built on Gno.land | Code auditors read the code. Sway reads live voting power, which changes without the code changing. Gno's own caller identity proves which realm reports, and the opt-in ledger turns that into a reusable standard. |
| Docs and demo (20%) | A clear README and a demo that clearly shows what the product does | This README, the demo video (link below), and `scripts/preview.sh`, which replays the takeover on a local chain for both the open and the guarded DAO. |

Submission checklist:

- Live deployment on the Gno.land testnet: yes, Onyx (`onyx-1`), links above.
- Public code repository: this repository.
- Genuine Gno component: four packages (`p/.../sway/power`, `p/.../sway/ledger`, `p/.../sway/view`, `p/.../sway/daokit`) and four realms (`r/.../sway/checker`, `r/.../sway/dao/open`, `r/.../sway/dao/guarded`, `r/.../sway/dao/playground`).
- README: this file.
- Demo video: https://youtu.be/k0L_QWY_Kog
- Short description: Sway stops quiet takeovers in Gno DAOs. It shows how many members it takes to pass or block a proposal, following every hand-over of votes, and its guard refuses any hand-over that would let one member decide alone.

## The problem

A DAO promises that a group decides. Members vote, and code counts the votes. But votes can be bought or handed to someone else, and power can quietly gather in one or two hands while the DAO still looks shared.

This has happened with real money:

- **Compound, July 2024.** A large holder built up voting power over about three months, through token purchases and hand-overs, and narrowly passed a proposal to move about $24 million of the treasury into a vault run by his own group. The proposal was later withdrawn after a public dispute.
- **Build Finance DAO, February 2022.** One member gathered enough votes to pass a proposal that handed over the token contract, minting keys and treasury. The DAO lost about $470,000.
- **Research on 54 DAOs** found that the largest delegate held about 45% of delegated voting power on average, and that a median of two delegates was enough to pass 50%.

Code audits cannot see this. The code does not change when votes move. Only the numbers do.

## What Sway answers

For any DAO that reports through the Sway ledger, Sway shows:

- **Pass Number:** the smallest number of members who together can pass any proposal.
- **Block Number:** the smallest number of members who together can stop any proposal.
- **Verdict:**
  - Red: one member can pass proposals alone under these rules.
  - Amber: a small group can pass proposals.
  - Green: no small group can.
  - Grey: not enough information. Sway never guesses.
- **The path:** for example `bob: 65 votes (bob 30 + ann 20 + di 15)`.
- **The same numbers under a two-thirds rule**, for comparison.
- **What if:** a free, read-only check of what a hand-over would change, before anyone makes it.
- **History:** every change in the verdict, with the time and the cause, stored on chain.
- **JSON:** the key numbers for other apps and dashboards.

Sway describes voting power under the stated rule. It does not claim that anyone owns or controls the whole organisation.

## How it works

```
DAO realm ──uses──> p/.../sway/ledger   (members, votes, hand-overs, guard, what-if)
    │                     └─uses──> p/.../sway/power   (the maths and plain-word reports)
    └──Report(cross)──> r/.../sway/checker  (verdicts, history, pages)
                               └─uses──> p/.../sway/view   (vote bar picture, verdict boxes)
```

1. A DAO keeps its voting power in the **Sway ledger**, a reusable package. Every change in power goes through it.
2. After each change, the DAO calls `Report` on the **Sway checker realm**. Gno itself tells Sway which realm is calling (`cur.Previous().PkgPath()`), so a realm can only report about itself, and users cannot report at all.
3. Sway works out the numbers, records a history line when the verdict changes, and serves the pages through `Render`.
4. The ledger can run the **Sway guard**: it refuses any hand-over or vote change that would turn a Green or Amber DAO Red. In the demo DAOs the guard setting is fixed at creation. In a real DAO, turning the guard off should itself need a group vote.

### What the code enforces

| Rule | How it is enforced |
|---|---|
| A realm can only report about itself | `Report` reads the caller with `cur.Previous().PkgPath()` and refuses calls that do not come from a realm |
| No hand-over may let one member decide alone (guard on) | `ledger.Delegate` works out the result first and refuses a change that turns Green or Amber into Red |
| No vote change may do it either (guard on) | `ledger.SetWeight` runs the same check |
| Hand-overs only between members, with no loops | `ledger.Delegate` refuses a hand-over to or from a non-member, and any change that would make the verdict Grey (a loop, or a chain longer than 32 steps) |
| A member who handed votes away cannot vote | `daokit.Vote` refuses it: the votes are cast by whoever holds them now |
| A proposal pays out only if it passes right now | `daokit.Execute` counts yes votes with the current hand-overs |
| Names cannot inject text into pages | member names allow only letters, digits, `_` and `-`, 1 to 64 characters (`ledger.ValidID`); DAO display names keep only letters, digits, spaces, `-`, `_` and `.` (`checker.cleanName`) |
| Storage stays bounded | at most 200 members per ledger, 100 history lines per DAO, hand-over chains of at most 32 steps |

### The voting model, stated exactly

- Each member has a whole number of votes.
- A member may hand all of its votes to one other member. Hand-overs follow chains: if Ann hands to Carol and Carol hands to Bob, Bob votes with all three.
- A proposal passes when `yes votes × Den > total votes × Num`. The demo DAO uses Num = 1 and Den = 2, which means more than half.
- No quorum, abstentions or vetoes are modelled.
- **Pass Number** is the smallest k such that the k largest final holders together pass the rule. Taking the largest holders first always gives the exact answer under this model.
- **Block Number** is the smallest k such that, without the k largest final holders, the rest can no longer pass the rule.
- Loops (A hands to B, B hands to A), hand-overs to unknown members, and chains longer than 32 steps give Grey with the reason.

Example with members holding 40, 35 and 25 votes under "more than half": Pass Number 2, Block Number 2. With 34, 33 and 33 under "more than two-thirds": one member can block alone, but two are needed to pass.

## Why Gno

- **Readable rules.** Gno stores the real source code on chain, so anyone can read exactly how Sway counts votes. Open the Source tab of any Sway page.
- **Pages from the chain.** Every verdict, path and history line is served by the realm's own `Render`. No external server is needed.
- **Reusable packages.** Any DAO, vault or group-savings realm on Gno can import the ledger in a few lines.
- **Honest boundaries.** A Gno realm cannot read another realm's private state. Sway therefore uses an opt-in standard and says Grey for realms that do not report, instead of guessing.

## Use the Sway ledger in your DAO

```go
import (
	"gno.land/p/g18pt48gtsxdrhdveuq7yay2nsacf35gpledwlmg/sway/ledger"
	"gno.land/p/g18pt48gtsxdrhdveuq7yay2nsacf35gpledwlmg/sway/power"
	"gno.land/r/g18pt48gtsxdrhdveuq7yay2nsacf35gpledwlmg/sway/checker"
)

// More than half of all votes passes; groups of 2 or fewer count as "small"; guard on.
var book = ledger.New(power.Threshold{Num: 1, Den: 2}, 2, true)

func Delegate(cur realm, to string) {
	from := string(cur.Previous().Address())
	if err := book.Delegate(from, to); err != nil {
		panic(err.Error())
	}
	checker.Report(cross(cur), "My DAO", book.Holders(), book.Delegations(), book.Threshold, book.SmallGroup, from+" handed votes to "+to)
}
```

Other realms can ask `checker.Verdict("<realm path>")` for `red`, `amber`, `green` or `grey`.

## Repository layout

```
p/power         vote maths, plain-word report, JSON (with tests)
p/ledger        the Sway ledger standard, including the guard (with tests)
p/view          draws the vote bar and verdict boxes for gnoweb pages (with tests)
p/daokit        a small demo DAO: members, a treasury of demo points, proposals (with tests)
r/checker       the Sway checker realm (with tests)
r/dao/open      demo DAO with the guard off: the takeover succeeds (with a test)
r/dao/guarded   demo DAO with the guard on: the takeover is refused (with a test)
r/dao/playground  open demo DAO with forms: anyone can try the takeover and reset it (with a test)
web/            the Sway web page (one HTML file)
skills/         the sway-check skill for gnomcp AI agents
scripts/        setup, local preview and testnet deploy scripts
gnowork.toml workspace file so local packages find each other
```

Package paths in the source use short local names (`gno.land/p/sway/...`, `gno.land/r/sway/...`). `scripts/deploy.sh prepare` switches them to the deployer's address before deploying.

## Run it locally

Requirements: the Gno tools (`gno`, `gnokey`, `gnodev`). On Windows, use WSL with Ubuntu.

```bash
# all tests
gno test ./...

# terminal 1: a local chain with the Gno web pages on http://localhost:8888
bash scripts/preview.sh chain

# terminal 2: play the takeover on the local chain
bash scripts/preview.sh story
```

Then open `http://localhost:8888/r/sway/checker` and `http://localhost:8888/r/sway/dao/playground`.

`scripts/preview.sh` uses gnodev's public test account, which exists only on local development chains and holds no value.

## Deploy to Onyx or mainnet

```bash
bash scripts/deploy.sh prepare   # copy, switch paths to your address, run all tests
bash scripts/deploy.sh upgrade   # deploy everything not yet on chain, in order, and set up the DAOs (password asked once)
bash scripts/deploy.sh status    # confirm every package is on chain
bash scripts/deploy.sh story open propose   # then vote, ann, di, execute (and the same for guarded)
bash scripts/deploy.sh play Hand ann bob    # any Playground function
bash scripts/deploy.sh film      # the whole takeover in both DAOs, password asked once
```

Put `mainnet` first to use Gno.land mainnet instead (for example `bash scripts/deploy.sh mainnet upgrade`); it uses chain `gnoland-1` and lower fees. Edit `ADDR` and `KEY` at the top of `scripts/deploy.sh` first.

## Evidence on Onyx (`onyx-1`)

Version 2 (the current pages):

| Step | Height | Transaction hash |
|---|---|---|
| Deploy `p/.../sway/view`, `p/.../sway/daokit`, `r/.../sway/checker`, `r/.../sway/dao/open`, `r/.../sway/dao/guarded`, `r/.../sway/dao/playground` | confirmed on chain with `scripts/deploy.sh status` (all eight packages live) | |
| `Setup` on the Open DAO (first report to the checker) | just before 1782556 | `e23Ny+0z59jU1sW1Wi9hMXu5eh3NZtwygT32o+fiGNE=` |
| `Setup` on the Guarded DAO | 1782556 | `V1R4KAU4+KvxpXezpvNZOg1ZyLOsFb0lTRyaIwramUI=` |
| `Reset` on the Playground DAO | 1782557 | `uqLzBxuTzF1HWifWgUtEizD9iX4rlO9zsg5WRiL3hzU=` |

The takeover, run on Onyx on 14 Dec 2026 with `bash scripts/deploy.sh film`:

| DAO | What happened on chain | Result you can check now |
|---|---|---|
| Open DAO (guard off) | Bob voted yes on proposal #1 (height 1860056, tx `tHV2FkuFlbEyeJnNy24Sh754qLuDi9kUbMVUjzFmBUw=`). Ann and Di handed their votes to Bob (30 + 20 + 15 = 65). Bob executed proposal #1. | Treasury 0, 1,000 points paid out to Bob, proposal #1 "Paid out" with 65 of 100 yes votes, Sway verdict **Red**. [Open DAO page](https://onyx.testnets.gno.land/r/g18pt48gtsxdrhdveuq7yay2nsacf35gpledwlmg/sway/dao/open) |
| Guarded DAO (guard on) | Bob proposed and voted yes. Ann handed her votes to Bob (50). Di's hand-over to Bob was refused by the guard. Bob's `Execute 1` failed on chain with `not enough yes votes: 50 of 100`. | Treasury still 1,000, proposal #1 open with 50 of 100 yes votes, Sway verdict **Amber**. [Guarded DAO page](https://onyx.testnets.gno.land/r/g18pt48gtsxdrhdveuq7yay2nsacf35gpledwlmg/sway/dao/guarded) |

Version 1 (first deploy, 10 Dec 2026, still live; its code is in this repository's history at commit `9aeb970`). `p/.../sway/power` and `p/.../sway/ledger` are shared by both versions.

| Step | Height | Transaction hash |
|---|---|---|
| Deploy `p/.../sway/power` | 1757325 | `Que/xFC3aU/TutJ42w1jRagYLz9EKIexIfHqBEUx4E0=` |
| Deploy `p/.../sway/ledger` | confirmed on chain by file query | |
| Deploy `r/.../sway` (version 1 checker) | 1757479 | `Fu5P+/GJEwW5MQHzDaXzhetXB7RipWqx7+asfJRYb9I=` |
| Deploy `r/.../sway/demodao` | 1757499 | `X04ROBN/4OTjofirojMoJ34UAdDk4tDpU7n0gEbCymE=` |
| `Setup` on demodao (first live report) | 1757607 | `XJw9KTRxS9vkRtWmZqubWHQi/CYSxpZCxnlXawXOIZ8=` |
| Deploy `r/.../sway/guardeddao` | 1758185 | `xX8AHux5PUK+yGsf4TdiXJINivAEnft1XpSCdSL8Q3g=` |
| Deploy `r/.../sway/playground` | 1761437 | `ayraT/9VZcYZsVuAyRaSvF6IVcewK2Q6l3mIlctECYc=` |

## Sway's maths on Gno.land's own GovDAO (one-time check)

GovDAO does not report to Sway, and there is no live Sway page for it. To test Sway's maths on a real DAO, we took GovDAO's public numbers from gno.land/r/gov/dao on 16 Dec 2026 and ran them through Sway's power package:

- Members: 6, all in tier T1, 3 votes each (18 in total).
- Rule: a proposal needs more than 66.66% of all voting power. Members who do not vote count against.
- Result: Pass Number 4, Block Number 3, largest share 16.66%, verdict Green. No single member and no pair can decide alone.
- A real match: proposal #23 passed with exactly 4 YES votes (66.67%).
- At launch, GovDAO started with one member who then added the others by proposal. Run through Sway, that planned start gives Red; it turned Green as members joined.

## Limits

- **One voting model.** Weighted votes, one pass rule, whole-vote hand-overs. Quorum, abstentions, vetoes and tiered caps are not modelled yet.
- **Self-reported data.** Each DAO reports its own numbers. Gno guarantees which realm sent a report, and the DAO's source code is public, so anyone can check how it reports. Sway cannot check a realm that does not use the ledger.
- **What the guard covers.** The guard blocks hand-overs and vote changes made through the ledger. It cannot stop a takeover that bypasses the ledger, and it does not model tokens borrowed inside a single transaction (flash loans).
- **People, not wallets.** Sway counts who controls the votes. One person who splits votes across many wallets looks like many members. Sway cannot tell people apart; that needs an identity layer.
- **GovDAO.** Gno's own GovDAO does not let outside realms read its member list on chain, so it is not checked here.
- **Demo members and points.** The five demo members are names controlled by the demo operator so the story can be shown with one wallet, and the treasury holds demo points, not real coins. Real accounts can `Join`, `Delegate`, `Undelegate`, `Propose` and `Vote` themselves.
