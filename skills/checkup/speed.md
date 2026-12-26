# Speed check

Read by the `checkup` workflow (`SKILL.md` in this folder).

What do people wait for, and what costs money for nothing?

## Where the numbers come from

Best first. Say which one each number is.

1. What the project already measures for real users: monitoring, logs, database
   statistics, the app store's performance reports, analytics.
2. The real app or service, timed on this computer with realistic data. In
   depth only.
3. A count: requests for one screen, rows fetched and never used, bytes sent,
   times something is drawn.

What matters is how often it happens, how long it takes, and who is waiting.
Set the bar before you look. For example: a tenth of a second, or a fifth of
the time, off something people open every day. Or a tenth off a monthly bill.

## Quick look

Read the numbers that exist. Then follow the code of the three things people
do most in this product (the memory bank or the README says what they are) and
count the trips, the rows and the bytes. Look at bills only where access is
already set up.

## In depth

One agent for each area this project has:

- **Starting up:** launch or first load, and what is loaded before anyone
  needs it.
- **What people use most:** work that blocks the screen, things drawn again
  without a change, lists that load everything.
- **Network:** trips one after another that could go together, the same
  request twice, large answers, missing caches.
- **Database:** one query per row, more fetched than used, missing or unused
  indexes.
- **On a device:** memory, battery, disk, and the size of the download.
- **Work nobody needs:** scheduled jobs with nothing to do, polling, logs
  nobody reads.
- **Bills:** what each service charges, and what drives it.

Then try the best candidates under bad conditions: a very large account, a
slow network, an old device, a connection that drops. Use made-up data in a
local copy, never a real account.

Leave out what happens once a month, gains nobody can measure, and tidying
with a speed label on it.

A bill you cannot see goes under `NOT CHECKED`, with the page that shows it.
Never guess a price.

## Proof for a fix

- The same measurement before and after, with the same data, over several runs.
- The same results for the same input, odd cases included: empty, huge,
  missing, two at once.
- What you expect for real users stays an estimate until it is measured there.
  Say what to look at after the release, and when.
