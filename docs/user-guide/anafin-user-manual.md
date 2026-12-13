# Anafin User Guide

Anafin is a Second Life HUD for sending Linden Dollar (L$) payments to a trusted person, based
on events that happen, buying of certain priviledges or activities, or making scheduled tributes.
It is also extendable and can be connected to other objects in world that will be able to incurr
payments or debt on behalf of the trusted person.

Anafin can transfer L$ from the wearer to a trusted person. It is both a fun and serious tool and
should only be used in an appropriate context between consenting adults. The wearer remains
responsible for granting permissions and for every setting that can result in a L$ payment to the
trusted person.

Most actions are found through the menu. You can also open the menu with `/3 menu`, or using the
remote control.

## 1. Before You Enable Payments

Anafin can automatically transfer real Linden Dollars (L$) to a trusted person, potentially under the
control or direction of someone other than yourself. Before enabling payments and giving someone
control over your finances:

- Confirm that the current Primary Owner and Trusted list are correct.
- Review recurring and event-payment settings.
- Choose a spending limit that you can afford.
- Keep only an amount in your L$ balance that you are prepared to lose.
- Make sure you understand which recipients and events can request a payment.

You are responsible for how you use Anafin and for any payments it makes. Use it at your own risk.
The creator does not guarantee that Anafin will always work correctly and is not responsible for
losses or unintended payments. Bugs, viewer permissions, network delays, and other glitches
can affect how it works.

**Before you begin:** agree on consent, limits, and how to handle payment disagreements before assigning
a Primary Owner.

## 2. Getting Started

1. Attach the Anafin HUD.
2. Touch the HUD, or enter `/3 menu`, to open it.
3. Open **Settings & L$**.
4. Choose **Enable L$**.
5. Accept the viewer's debit-permission request.

## 3. People and Access - roles

### Wearer

The avatar wearing the HUD. The wearer controls payment permission, payment settings, resets, and
initial access setup.

### Primary Owner

The main recipient for Tribute, recurring payments, autopay, Debt, tax, and other Owner payments.
The Owner can manage access, RLV settings, Debt, interest, recurring payments, event payments, and
Automatic Tax.

### Trusted

A contact who can use selected payment and menu features. Trusted avatars can manage some RLV
restrictions, but cannot change the Owner, manage Debt, use the Main Menu Lock, or change Temporary
Lift Settings.

### Other avatars

Protected menus and actions are available only to authorized users.

Before a Primary Owner is assigned, the wearer is the initial administrator and may assign the first
Owner. Afterward, access changes are managed by the Primary Owner. The wearer keeps wearer-only
controls such as debit permission and Reset All Data.

## 4. Main Menu

The main menu shows the Anafin status summary and buttons to open submenus.

### Status

Shows payment status, debit permission, spending limit, totals, Debt, tax, True Balance, access,
RLV, automatic-payment settings, lift status, and Primary Owner.

### Payments

Opens payment actions for the wearer, Owner, or Trusted users.

### Automatic Payments

Opens Recurring Payments, Event Payments, External Requests, or Tax. From the Main Menu, the wearer
can open it before a Primary Owner is assigned; afterward, it is available to the Primary Owner and
Trusted users. The Remote HUD shows `Auto Payments` when authorized.
Automatic Tax is visible and configurable only by the Primary Owner.

### Settings & L$

Wearers manage payment permission, the spending limit, True Balance, and floating status text.
Use **Show Text** to toggle the HUD's floating status text. Before assigning a Primary Owner, the
wearer can open **Debt and Interest** from the Main Menu.

### Debt and Interest

Opens Debt & Interest settings for the wearer before a Primary Owner is assigned or for the Primary
Owner. The menu provides Debt settlement, interest, and Debt restriction controls.

### People & Access

View the Owner and Trusted list, or manage access if you have permission.

Unavailable menu actions appear as `--`.

### RLV Restrictions

Manages supported RLV restrictions and temporary paid lifts.

### Update

The wearer can update Anafin, which also works when AnaFin is RLV locked.

## 5. Payments

### Pay Owner

Sends a L$ payment to the current Primary Owner. Assign an Owner before using this action.

### Tribute

Fixed Tribute buttons are available to the wearer and Primary Owner. Tribute payments go to that
Owner.

### Withdraw

Available to the Owner and Trusted users. The selected recipient receives the full amount if it
fits the limits. A failed withdrawal does not become Debt. Review this permission carefully:
authorized Trusted users can direct a payment to themselves.

### Pay for IM

Wearer-only. Choose an avatar you want to IM with, confirm the amount, and pay for the lift. After payment, you can
start, receive, and send IMs for the lift duration.

### Lift Buy/Pay

Wearer-only. Pay the configured amount to temporarily allow the wearer to use Buy and Pay actions when they were
restricted by RLV.

Before confirming, check the recipient and amount. An RLV lift starts only if the full amount fits
the limits and the payment succeeds. A failed payment creates no Debt and grants no lift.

Payment related status messages, including failures and timeouts, are communicated to the Primary Owner by IM.
The wearer, Trusted users, and other recipients receive notices only when they are in the same region.

## 6. Spending Limit

Open **Settings & L$** to find:

- **Enable L$ / --** — Requests debit permission and enables payments. Once enabled, payments remain
  enabled until the HUD is reset, debit permission is lost, or the Primary Owner changes or is
  released.
- **Set Limit** — Sets the current real-payment allowance.
- **Use Limit** — Turns the spending allowance on or off.
- **True Balance** — Enables a viewer-balance estimate used to reduce transfer risk.
- **Refresh Balance** — Requests a new True Balance check.
- **Show Text** — Toggles the HUD's floating status text. Payment-related flash text remains
  visible while its flash is active.
- **Reset** — Clears the saved Anafin data and resets the HUD. This is available only to
  the wearer while RLV is unlocked.
- **Update** — Starts an update using the in-world update object.

### When Use Limit Is On

Real transfers use the allowance set by the limit. This includes Debt settlement and Automatic Tax. If an eligible
payment is larger than the remaining allowance, Anafin sends up to the remaining amount and adds the
rest to Debt. With no allowance left, the full eligible payment becomes Debt. Withdrawals, Debt
settlements, and lift payments start only when the full amount fits the limits.

### When Use Limit Is Off

Set Limit applies only when you turn Use Limit on again later.

### Setting a Limit While Debt Exists

Anafin first tries to pay the smaller of the new limit or current Debt to the Primary Owner. It
sends the full payment or none of it. If it succeeds, Debt decreases and the leftover amount
becomes the new allowance. If the payment cannot start or fails, the limit and Debt stay the same.

### Turning Use Limit On

Turns on the saved allowance. If you have Debt, Anafin tries to pay the smaller of the allowance or
the Debt. Anafin sends the full amount or none of it.

Before a transfer starts, Anafin reserves the amount from your limit. If the transfer fails, Anafin
returns that amount to your limit.

If Anafin gets no feedback from the Second Life servers within 30 seconds, the payment status is unknown.
Anafin reports the timeout, keeps the amount reserved, and ignores later results. The payment may still have gone
through, even if it is absent from Anafin's totals or Debt. Check your transaction history before
trying again.

## 7. To Debt Limit

The To Debt limit can record small eligible payments as Debt instead of sending them right away. This mode is
used to avoid a lot of small L$ transfers to the Owner, spamming the chat with messages.

With a positive limit:

- Eligible Tribute, Owner payment, autopay, external request, and Bump payments are recorded as
  Debt when the amount is at or below the To Debt limit.
- Recurring payments, Withdrawals, RLV lift purchases, Debt settlement, and Automatic Tax do not use
  this shortcut.

Set the limit to zero to turn this option off.

To settle this Debt, use **Settle Debt** or enable the recurring Debt settlement interval. This
interval is independent of the To Debt limit.

## 8. Debt and Debt Settlement

Debt is money owed to the current Primary Owner. It can come from:

- A payment shortfall caused by the spending limit.
- A failed Debt-eligible payment.
- Payments routed to Debt by the To Debt limit.
- A True Balance or allowance shortfall.

Debt goes down when a real payment to the Primary Owner succeeds or when you use Wipe Debt.
Connected external and trusted objects may also reduce Debt.

### Manual Settlement

Wearers, Owners, and Trusted users can choose **Settle Debt** from the Main Menu or **Debt &
Interest**. Anafin tries to pay the full Debt if it fits your remaining limit and confirmed True
Balance.

### Recurring Settlement

Open **Debt & Interest** and set **Settlement Interval**. Enter a whole number of minutes.
Set it to zero to stop automatic settlement.

Manual **Settle Debt** remains available when automatic settlement is disabled.

### Settlement Results

Debt decreases after a successful payment. If the payment cannot start or fails, Debt stays the
same.

### Wipe Debt

Clears the stored Debt without paying it.

## 9. Debt Interest and Restriction

The Primary Owner can open **Debt & Interest**. If interest is enabled, the wearer has to pay a recurring interest
over outstanding debt. This is to motivate to settle the debt soon.

- **Interest %** — Sets how much interest is added to Debt each interval.
- **Interest On/Off** — Starts or stops scheduled Debt interest.
- **Interest Frequency** — Sets the interest interval in whole minutes. The default is 1,440 minutes (one day).
- **Debt Restrict** — When on, RLV can restrict the wearer's Buy and Pay actions while Debt is
  above zero. The restriction lifts when Debt reaches zero.

## 10. True Balance

True Balance estimates how many L$ the wearer really has available, as displayed in the viewer screen.
Anafin uses this estimate to limit later payments and calculate Automatic Tax.

Balance checks work by paying amounts of L$ from the wearer to the wearer themselves. If the payment goes
through, the wearer has this amount in their account. If not, we lower the amount and try again.
A balance check can take several seconds. Anafin requests a check when:

- True Balance is enabled.
- An ordinary payment fails.
- Debit permission becomes available.
- Debt exists and a check is needed.

### Use Limit Off

- Without a confirmed estimate, Anafin still tries ordinary payments.
- Debt settlement waits for a new check. The check may start a real Debt payment.

### Use Limit On

Anafin may try a payment up to the remaining allowance while it waits for a confirmed balance
estimate.

### With a Confirmed Estimate

Anafin uses the estimate to limit payments. Payments that must be paid in full start only when the
full amount fits.

A completed check updates the estimate and may request an Automatic Tax payment. The check alone
does not reduce Debt. Debt decreases after a real payment or when you use Wipe Debt.

## 11. Automatic Tax

Open **Automatic Payments**, then choose **Tax**. The wearer can change these settings when no
Primary Owner is set; otherwise, only the Primary Owner can change them. If enabled, tax has to be
paid on every transfer outside of AnaFin, when buying L$ or paying while shopping.

**Tax On/Off** starts or stops Automatic Tax. **Tax %** sets the tax rate. **Refresh Balance**
checks the exact balance for the calculation. Anafin compares the new balance with the last known
balance, taking confirmed Anafin payments into account. It uses the size of the change, whether the
balance went up or down. Anafin multiplies this amount by the tax rate and rounds down to whole L$.
The first balance check always only sets the starting balance and creates no tax.

Automatic Tax:

- Goes to the current Primary Owner.
- Runs before Debt settlement started by a balance check.
- Follows the spending limit when Use Limit is on.
- Follows a confirmed True Balance estimate when available.
- Adds any capped shortfall or confirmed failed payment to Debt.

Use the usual Debt settlement actions to pay existing Debt. If Anafin cannot start a tax payment,
it will not try again automatically. This can happen when payments are off or no Primary Owner is
set. A payment without a confirmed result may affect the next tax calculation.

Set **Tax On/Off** to off to stop new tax calculations. A Tax % of zero also stops tax.

## 12. Recurring Payments

Recurring payments always target the current Primary Owner.

- **Regular amount** — The normal amount for each recurring cycle.
- **Nearby amount** - An optional second amount charged when the Owner is nearby. Set it to zero
  to disable it.
- **Frequency** — Enter hours and minutes, for example `1,30`. The interval must be positive.
- **Goal** — Stops recurring after a positive total of confirmed payments is reached. Payments
  already started can still complete and increase the total. Set the goal to zero for no goal.
- **Recurring On/Off** — Enables or disables the recurring schedule.

Each cycle requests the regular payment. If the Owner is nearby, Anafin requests the nearby payment
on its next check. If another payment or balance check is in progress, Anafin skips the nearby
payment and reports this; it does not retry. If you set no regular amount, Anafin requests the
nearby payment when the cycle is due. Cycles continue while payments are processing.

Assign a Primary Owner before starting recurring payments. Review the amount and frequency first.

## 13. Event Payments

Open **Automatic Payments**, then choose **Event Payments** to review the individual triggers.

### Activities

- **Login** — Requests one payment after startup, subject to its grace period.
- **Teleport** — Charges after a region change.
- **Owner Login** — Requests a payment when the Owner comes online, subject to the grace period.
  Anafin reports failed or skipped requests and does not retry them automatically.
- **Lost Focus** — Charges when the wearer looks away from the Owner beyond the camera or distance
  checks. A grace period and minimum amount can be configured.

### Time Away

Tracks how long you wear the HUD. If you wear it for less than the daily minimum, Anafin requests
one payment that day. You can set the UTC offset and a daily payment cap.

### AFK Challenge

Uses an AFK responder that the Primary Owner has approved. Enter the answer before time runs out.
Anafin can charge for a wrong or missed answer; a correct answer is free. Use **AFK On/Off** to
control the feature. Choose **Anywhere**, **Check Near**, or **Check Away** to set when challenges
can happen: at any distance, within 5 metres of the Primary Owner, or more than 5 metres away.
Compatible responders may use different questions and screens.
The AFK settings and status views show whether an AFK responder is currently connected and identify
its object and owner when available.

An example in-world AFK responder is available for use with Anafin. Keep the wearer near the
responder and in the same region while AFK challenges are active. If the wearer leaves the
responder's region, its answers cannot reach Anafin and missed-answer charges still apply.

If the responder resets or switches to another Anafin during a challenge, it cancels the
challenge locally. The previous Anafin may continue sending challenges and charge for missed answers
until the responder reconnects or the Anafin HUD clears its pairing.

Anafin waits for the set interval, then sends a challenge to the responder. You have until the
timeout to answer. A correct answer costs nothing. A wrong or missed answer requests the matching
payment. Anafin reports whether you answered correctly, answered incorrectly, or timed out.
The next interval starts after each challenge ends. Changing the interval restarts the wait after
the current challenge. Set the minimum interval to no more than the maximum.

### External Payment Requests

Open **Automatic Payments**, then choose **External Requests**.

Allows an external object to request a payment to the current Primary Owner. The Primary Owner must
approve each object before it can connect and pair to Anafin. One approval covers both AFK and
external payment for that object. The object registers one application at a time. A positive request
makes a normal payment. A negative request reduces Debt by up to that amount. This feature is
disabled by default. Anafin uses available payment capacity first and adds any unpaid shortfall to
Debt.

The Primary Owner must be within 10 metres of the Anafin HUD when approving an external object.

An approval request expires after 30 seconds. The object can send another request. **Object Status**
shows approved and blocked objects. A confirmation means Anafin accepted the request for processing;
it does not mean the payment finished.

Use **Wipe Approvals** to clear all approvals and blocked objects. Choose **Block** to block an object.

### Bump Payments

When enabled, requests a payment after you bump the Primary Owner or a Trusted contact. Anafin sends
an apology to both of you. Every payment goes to the Primary Owner. A cooldown prevents repeated
payments and apologies. Bump Payments are disabled by default.

## 14. RLV Restrictions

When you login, attach or start Anafin, it checks for an RLV-enabled viewer. It re-applies
your restrictions that were active before.

Open **RLV Restrictions** to manage:

- **Start IM** — Controls starting a new IM conversation.
- **Receive IM** — Controls receiving IM messages.
- **Send IM** — Controls sending IM messages.
- **Allow Owner** — Adds temporary IM exceptions for the current Primary Owner
- **Buy** — Restricts or allows Buy actions.
- **Pay** — Restricts or allows Pay actions.

The Main Menu **Lock** control prevents the wearer from detaching the HUD. The wearer can use it
before assigning a Primary Owner; afterward, only the Primary Owner can use it.

Before assigning a Primary Owner, the wearer may manage RLV settings and Temporary Lift Settings.
Afterward, the Primary Owner and Trusted users can manage RLV restrictions, and the Primary Owner
manages Temporary Lift Settings.

## 15. Temporary RLV Lifts

Lift Settings offers two paid lifts:

- **IM lift** — Adds temporary exceptions for starting, receiving, and sending IM to a selected
  avatar.
- **Buy/Pay lift** — Temporarily allows Buy and Pay actions for the wearer.

You can set the amount and duration for each lift. The default is L$10 for 10 minutes.

A temporary lift is granted only after the full payment is confirmed. Resetting or reattaching the HUD clears temporary lifts.

## 16. Remote Control HUD

The optional Remote Control lets an authorized person view another Anafin and open its menu.
The remote shows the connection status and the connected Anafin status. Its **Auto Payments**
button is available to the wearer only when no Primary Owner is assigned; afterward it is available
to the Primary Owner and Trusted users.

## 17. Check Status and Fix Problems

Use **Status** for a full report of all settings, payment, access, scheduled, balance, tax, and RLV state.

### Get a Payment Started

Check that payments and debit permission are on. Check your remaining limit and True Balance. Make
sure the payment is going to the current Primary Owner.

### Check an External Object

The Primary Owner must approve each external object; one approval covers AFK and external payment.
To accept payment requests, also turn on **External Requests** in **Automatic Payments**. A
connection response confirms that the object is approved and connected.

### Refresh True Balance

Turn on True Balance and grant its permission. Then choose **Refresh Balance** and wait for the
check to finish.

### Check Automatic Tax

Automatic Tax needs to be on, the tax rate must be above zero, and Anafin needs an exact balance
check. Confirmed Anafin payments do not count toward the tax difference.

### Check a Temporary Lift

Check that the full payment succeeded and the lift is still active. An IM lift (exception) applies only to one
selected avatar. A Buy/Pay lift applies to the wearer.

If a payment result is delayed, wait and check the viewer transaction history. Do not assume a
pending or failed transfer succeeded.

## 18. Resetting and Ownership

### Reset All Data

The wearer can use this while RLV is unlocked. It clears saved access, payment, schedule, Debt, tax,
and RLV settings, then resets the HUD.

## 19. First-Time Defaults

### Payments and Limits

| Setting | Default |
| --- | --- |
| Payments | disabled |
| Use Limit | enabled |
| Spending limit | L$10000 |
| Debt | L$0 |
| True Balance | disabled |
| Tax percentage | 10% |
| To Debt limit | L$0 |

### Recurring Payments

| Setting | Default |
| --- | --- |
| Regular amount | L$20 |
| Nearby amount | L$10 |
| Frequency | 10 minutes |
| Goal | L$240 |
| Status | disabled |

### Scheduled Payments

| Setting | Default |
| --- | --- |
| Login | L$10; disabled |
| Teleport | L$10; disabled |
| Owner Login | L$10; disabled; 5-minute grace |
| Lost Focus | L$10; disabled; 1-minute grace |
| Time Away | L$10; disabled; 60-minute minimum; no cap |
| AFK challenge | L$10 missed; L$25 wrong; disabled |
| AFK interval | 10-20 minutes |
| AFK answer time | 30 seconds |
| External requests | disabled |
| Bump payment | L$10; disabled; 5-second cooldown |

### Debt Scheduling

| Setting | Default |
| --- | --- |
| Settlement interval | 15 minutes |
| Interest | 0%; disabled; 24-hour interval |

### RLV

| Setting | Default |
| --- | --- |
| RLV restrictions | off |
| RLV lock | off |
| Debt restriction | off |
| IM lift | L$10 for 10 minutes |
| Buy/Pay lift | L$10 for 10 minutes |

## 20. Updating Anafin

Use an in-world update object to update the worn Anafin HUD.
You can even update Anafin while the RLV Lock is on.

1. Wear Anafin and rez the update object in the same region.
2. In Anafin, choose **Settings & L$ → Update** to start the update. Use only a trusted update
   object and contents.
3. Keep Anafin and the update object in the region while the update runs.

The update object and Anafin must have the same owner. Your settings stay saved during the update.
Anafin reports missing required scripts in chat. If the update is incomplete, check the update
object's contents and retry. A running script may still be an older version.
Afterward, test Anafin to check that it works as expected.

## More Documentation

For more documentation: https://anatovaakina.github.io/anafin-docs/
