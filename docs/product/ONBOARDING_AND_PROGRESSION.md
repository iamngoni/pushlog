# Pushlog Onboarding and Progression

## Product Decision

Pushlog serves beginners and experienced users through the same three steps: a best set, some days, and a look at the plan they make. Nothing is asked that the app can work out or that can wait.

The default plan is 12 weeks. It can be 8 or 16, and its target, days, and length can all be changed from the plan page later.

## Reference Patterns

The following Mobbin flows were reviewed as structural references. Pushlog borrows interaction patterns, not visual identity.

- [Tonal: Setting up a fitness profile](https://mobbin.com/flows/9f597ed6-aea4-4ec7-b573-48ea7484b164): single-topic steps, goal grouping, a final confirmation summary, and editable preferences after onboarding.
- [Equinox+: Personalizing a program](https://mobbin.com/flows/754cee5d-c1f4-44a7-9ae9-5e09474db3a3): goal selection followed by a simple physical assessment and a clear generated-program explanation.
- [Pliability: Tailoring content](https://mobbin.com/flows/ba530414-fbc6-4e1f-a353-bbed6c52305a): a short, skippable experience and frequency flow.
- [Duolingo: Onboarding](https://mobbin.com/flows/7d7aacbe-213b-471e-8b1f-b5b7087bcb65): one decision per screen, a persistent progress rail, self-reported level, daily commitment, and a recommended path.
- [Pliability: Marking a challenge as complete](https://mobbin.com/flows/0991bfd8-c3da-4dad-b151-f25189371484): weekly consistency, compact streak context, and a post-session difficulty check.
- [Atoms: Habit reminder](https://mobbin.com/flows/0d561da1-ec6b-4741-a57c-a63e0749a119): reminders tied to an individual routine and weekly frequency rather than a generic daily alarm.

### Patterns to Use

1. One meaningful decision per screen.
2. A visible step rail with back navigation and saved answers.
3. Choice rows with concise explanations, not unlabeled icons.
4. A baseline assessment that can be completed now or entered manually.
5. A generated plan summary that explains the first week and remains editable.
6. A fixed primary action that is disabled until the current answer is valid.
7. Account creation after the user understands the value of the plan, when the data migration path is ready.
8. One post-session question that can improve future targets.

### Patterns to Reject

1. Mascots as the primary source of instruction.
2. Artificial currencies, XP, loot, badge walls, and reward claims.
3. Daily streak pressure that ignores planned rest days.
4. Long inspirational quotes in completion summaries.
5. Height, weight, age, or demographic questions that are not required by the push-up plan.
6. Dense dashboards that present every metric before the user asks for it.

## Evidence Boundary

Pushlog is a training planner and log, not a medical device or a guarantee of a future performance result.

The 2026 American College of Sports Medicine position stand found that progressive resistance training improves strength and physical performance, that consistency is more important than unnecessary complexity for most healthy adults, and that bodyweight and home-based training can be effective. It also found benefits from at least two resistance-training sessions per week and two to three sets for strength-focused work.

The Physical Activity Guidelines for Americans recognize push-ups as muscle-strengthening activity, recommend muscle-strengthening activity on at least two days per week, and advise inactive adults to start with small amounts and build over time.

Sources:

- [ACSM 2026 resistance-training update](https://acsm.org/resistance-training-guidelines-update-2026/)
- [ACSM 2026 position stand on PubMed](https://pubmed.ncbi.nlm.nih.gov/41843416/)
- [Physical Activity Guidelines for Americans](https://health.gov/paguidelines/second-edition/pdf/Physical_Activity_Guidelines_2nd_edition.pdf)

The sources do not provide a universal push-up progression formula or guarantee that a chosen repetition target will be reached in 12 weeks. Pushlog must present the user's target as an aspiration, expose how each training target is calculated, and adapt from actual performance.

## Setting Up a Plan

### 1. Your best set

"How many can you do in a row?" A slider, or the camera counts a set there and then. The number on the button is the answer, so nobody has to guess what "Continue" will save.

Someone who cannot do one yet switches to push-ups from the knees, and the whole plan is then counted that way until they are ready to leave them behind. The page says to stop if it hurts.

### 2. Your days

Two to five days of the week. Monday, Wednesday, and Friday are chosen already. The rest days are shown as part of the plan.

### 3. Your plan

Every week of the plan, drawn as the reps in one session, so the climb can be seen before it is agreed to. The goal, the target, and the length can be changed here, and the drawing follows. A reminder is set for 7:00 on training days, and can be moved or switched off.

The button says what happens next: start today, or on the first training day. The note under it says that the target is something to aim for and not a promise.

### What is no longer asked

Experience level, coaching style, and how a streak counts were each a page of their own, and changed little that anyone would notice. The values are still stored with a plan, because older plans have them. Someone whose best is under six starts with two sets, and everyone else with three.

## Progression Model

The model is simple on purpose, and stored with a version so that a later one does not rewrite a plan somebody is in the middle of.

1. A set asks for about half of a best: enough to do several of, and never all of it.
2. The best that the plan works from climbs in a straight line from the starting best to the target.
3. The suggested target adds at most two reps to the best each week.
4. Every fourth week asks for a new test. The weeks after it climb from the result, and the weeks before it stay as they were.
5. Changing the target, goal, or length changes this week and the ones after it. Changing the days never changes the numbers.
6. Weeks that are over keep the days and reps they had, so History cannot be altered by a later choice.

The rules are held by property tests in `test/training/models`.

## Daily Loop

Today answers four questions in order:

1. Is today a training day or a rest day?
2. How many, and how many are left?
3. Which set is next?
4. What do I press?

The main button counts the next set. Reps done without the phone are added by sliding along the set itself. On the watch, `+1` and `+10` do the same.

When the last rep is in, the page turns lime and says so. Extra reps are welcome and are drawn as extra.

## After a Set

1. Every rep is shown, with how deep it went and how long it took. A miscount can be put right.
2. "How hard was it?" takes a number from 1 to 10, on the phone or the watch. It can be left alone.
3. The page says what the set does to today, and to the gap with the friend ahead.
4. Save keeps it. Discard asks first.

Nothing social stands in the way of saving a set.

## Internal Testing Gate

- A plan can be set up, changed, tested, and started again.
- Existing users receive a safe migration path and are not forced to lose workout data.
- Plan calculations and serialization have unit tests.
- Today, counting a set, adding reps by hand, History, reminders, export, clearing history, and signing in all work.
- Android internal app bundle and iOS archive build successfully from clean source.
- Store listings explain camera, HealthKit, watch, account, and data-deletion behavior accurately.
- Real-device checks cover counting with the camera on both platforms, HealthKit and Health Connect, Apple and Google sign-in, and a set without the watch.
