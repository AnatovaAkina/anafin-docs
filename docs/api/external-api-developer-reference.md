# Anafin External API Developer Reference

## Contents

- [1. Overview](#1-overview)
  - [How it works and about safety](#how-it-works-and-about-safety)
  - [Usage with different configurations](#usage-with-different-configurations)
- [2. Getting started](#2-getting-started)
- [3. Pairing](#3-pairing)
  - [Public pairing data](#public-pairing-data)
  - [Pairing modes](#pairing-modes)
  - [Pairing status](#pairing-status)
- [4. Linked-message protocol](#4-linked-message-protocol)
  - [Linked-message format](#linked-message-format)
  - [Common operations](#common-operations)
  - [Asynchronous behavior](#asynchronous-behavior)
- [5. Application operations](#5-application-operations)
  - [AFK](#afk)
  - [External payment](#external-payment)
  - [RLV status](#rlv-status)
- [6. Anafin remote HUD display API](#6-anafin-remote-hud-display-api)
  - [Channel](#channel)
  - [Authorization](#authorization)
  - [Requests](#requests)
  - [Status reply and broadcast](#status-reply-and-broadcast)
- [7. Public examples](#7-public-examples)
  - [AFK responder](#afk-responder)
  - [Payment example](#payment-example)

## 1. Overview

This reference describes the external API for third-party LSL or SLua applications that connect
to Anafin. It provides two examples: the AFK responder ("Away From Keyboard" checker) and the
external payment example, both of which use this contract. The AFK responder is a functional AFK
challenge tool; the payment example demonstrates how an external object can request L$ transfers
through Anafin. External objects can be rezzed in-world or attached by the Anafin wearer or
another avatar.

An external object contains one or more application scripts and the Anafin pairing
script. The pairing script manages the connection; the application provides
its own user interface and behavior. They communicate within the same
linkset:

- **Linkset Data** holds the latest pairing status.
- **Linked messages** carry application requests, events, and errors.

In this document, **pairing script** means `anafin-external-api`. It is supplied
with Anafin in Second Life and is intended to be read only. Third-party developers
provide the application script that uses this API.

The API supports one selected Anafin and one registered application per
external object. AFK and external payment use the same pairing; registration
identifies which application is active. Only two applications are defined for
now, AFK and PAYMENT.

### How it works and about safety

The Primary Owner set in Anafin authorizes
the shared pairing for AFK and external payment. Anafin remains responsible
for feature settings, payment authorization, and accounting. So Anafin can be
seen as the central "banking" authority while external applications connect to
it to request true L$ transfers.

Before you start, read the disclaimers in the user
manual: `## 1. Before You Enable Payments`. Note that Anafin L$ transfers can only go to
the Primary Owner and some
can go to a Trusted user, never to a third party. Additionally, payments from external objects can
only go to the Primary Owner, never to Trusted users or someone operating the external object.
The Anafin wearer has to give consent by selecting the Primary Owner and Trusted users
before any payment can be made at all. Then the Primary Owner has to approve pairing of
external objects. Finally, communication between external objects and Anafin uses a shared-secret
proof handshake to discourage spoofing and replay. In Second Life payments can
fail and messages can be lost. Unconfirmed or unknown outcomes must not be presented as completed
payments. The trust between Primary Owner
and the Anafin wearer will provide the basis of correcting payment disagreements.

While the AFK application is a special one
already defined in the Anafin HUD itself, external applications can be
anything your creativity can come up with, it could even be an AFK game that works differently from the implemented
AFK application.

The Anafin developer cannot provide support for external applications developed by third parties.

### Usage with different configurations

The external object and the Anafin HUD are separate objects. The application
script and the pairing script must remain in the same external-object linkset,
but that object can be deployed in several ways:

| Configuration | Description |
| --- | --- |
| Same avatar | The external object and the Anafin HUD are attached to the same avatar. |
| Different avatars | The external object and the Anafin HUD are attached to different avatars. |
| Rezzed object | The external object is rezzed in-world while the Anafin HUD is attached to an avatar. |
| Different owners | The external object owner, HUD wearer, and Anafin Primary Owner may be different avatars. |

Pairing approval still applies in every configuration. The Primary Owner must be within 10 metres
of the Anafin HUD when approving an external object. For the AFK challenge application for example
we could have either:

- The AFK challenge object attached as HUD of the Anafin wearer, possibly RLV locked. In this way the wearer always has access to it.
- The AFK challenge object somewhere in world. In this case, the wearer has to keep close to it in order for it to work. Going away might mean missed challenges cost you.

## 2. Getting started

1. Add the pairing script and your application script to the same linkset.
2. Read the pairing data keys at startup.
3. Register the application, select a pairing mode, and handle application
   events using linked messages. Handle pairing data changes in
   `linkset_data`. In manual mode, request pairing with a wearer UUID.
4. Handle errors and asynchronous responses in your application UI.

## 3. Pairing

### Public pairing data

The pairing script publishes one value per Linkset Data key. The public
script reads the shared keys with `getPar()` or
`llLinksetDataRead()`; each script supplies its own helpers. Values are
strings and can be used as shown without parsing a compound value.
The examples provide a `getPar(name, fallback)` helper for reading
Linkset Data.

| Parameter | Key | Type and value |
| --- | --- | --- |
| Pairing mode | `pairing_mode` | String: `AUTO` or `MANUAL`. |
| Pairing state | `pairing_state` | String: one of the states in [Pairing status](#pairing-status). |
| Pairing connection | `pairing_connected` | String: `1` while recent valid Anafin traffic is current; `0` after disconnect, timeout, or adapter startup while reconnecting. |
| Application | `pairing_application` | String: the registered application, such as `AFK` or `PAYMENT`; empty when none is registered. |
| Paired wearer | `pairing_wearer` | Cast to `key`: the paired wearer's UUID, retained while disconnected; `NULL_KEY` when no pairing is established. |
| Primary Owner | `pairing_primary_owner` | Cast to `key`: the last paired Primary Owner UUID, retained while disconnected; `NULL_KEY` if no pairing is established or no Owner is assigned. |
| Anafin detach status | `anafin_rlv_detach` | String: `y` or `n` from Anafin's current RLV detach policy, or `UNKNOWN` when no connection is active. |

The pairing script is the sole writer of these keys. Linkset Data is shared
by scripts in the object, so this ownership is a convention rather than an
access-control boundary.

### Pairing modes

The pairing script supports two modes:

| Mode | Behavior |
| --- | --- |
| `AUTO` | Periodically search for an Anafin while seeking a connection. |
| `MANUAL` | Wait for the application to request a connection to a specific wearer. |

Register an application using `REGISTER` before pairing. The pairing script
stores the application in Linkset Data and restores it after reset. A
different application replaces the previous registration. Discovery starts
only when an application is registered.

Select the mode using `SET_PAIRING_MODE`. The pairing script stores the
selection in Linkset Data so it survives script resets. On first startup,
when no mode has been saved, it initializes the mode to `MANUAL`. In `AUTO`
it searches for an initial pairing; in `MANUAL` it waits for a `PAIR` call.
Once established, the pairing identity and wearer are restored after a
script reset and the adapter retries that same wearer. Changing modes does
not replace an established pairing.

Switching modes before pairing changes how the next initial pairing starts.
After pairing, `AUTO` and `MANUAL` both reconnect only to the saved wearer.
Use `RESET` before selecting a different wearer.

### Pairing status

The `pairing_state` key reports:

| State | Meaning |
| --- | --- |
| `IDLE` | No pairing attempt is active. |
| `ANNOUNCING` | The object is announcing itself. |
| `WAITING_FOR_APPROVAL` | The object is waiting for an approved response. |
| `CONFIRMING` | The connection is being confirmed. |
| `PAIRED` | A durable pairing identity has been established. It remains until `RESET`, including during disconnects and reconnect attempts. |

`PAIRED` describes the one-off identity pairing, not current transport
availability, feature enablement, or payment authorization. Use
`pairing_connected` to decide whether to start application operations, and
handle API errors even when it is `1`.

`pairing_connected` is `"1"` while valid liveness traffic is current and
`"0"` while disconnected or recovering. The two values are separate
Linkset Data writes, so an update can briefly expose an intermediate
combination. Anafin probes every 10 seconds; the adapter retries every
30 seconds during recovery. If no valid traffic is received for more than
20 seconds, the adapter drops the runtime connection and listener, sets
`pairing_connected` to `0`, and keeps `pairing_state` at `PAIRED`. Timer and
message delivery can be delayed by the simulator.

On script startup, the adapter keeps an established `PAIRED` state and its
wearer/Owner snapshots, starts with `pairing_connected=0`, and retries the
saved wearer. A missing state key is read as `IDLE`. Only the explicit
`RESET` call clears the established pairing and generates a new pairing ID;
the new identity requires approval again. The published snapshot may be
stale if the pairing script stops without resetting.

The adapter initializes both UUID keys to the string form of `NULL_KEY` when
there is no established pairing. It publishes the paired wearer's UUID and
the Primary Owner UUID received at confirmation. These snapshots are retained
through disconnection and refreshed after reconnection. `NULL_KEY` for the
Primary Owner means that no Owner is assigned or that none has yet been
received.

Pairing state and connection keys are separate writes, so scripts must handle
intermediate values while a connection changes.

Use the LSL `linkset_data(integer action, string name, string value)` event to
observe changes. On `LINKSETDATA_UPDATE` for a pairing key, read the key
for its latest published value. When an active operation must be cancelled
on disconnect, observe updates to `pairing_connected` and cancel when its
latest value is `0`; do not wait for `pairing_state` to leave `PAIRED`.
Refresh the relevant data if a key is deleted or the datastore is reset; the
pairing script then supplies its documented fallback value. The event also
reports bulk deletion, so refresh after a `LINKSETDATA_MULTIDELETE` event.

Read the keys on startup and after your application script resets; changes
that occurred while the script was not running are not replayed. Writing the
same value again does not produce a change event.

## 4. Linked-message protocol

### Linked-message format

Requests and events use `llMessageLinked()` and message number:

```lsl
integer MSG_ANAFIN_EXTERNAL_API = 1011;
```

Use `LINK_SET` to reach scripts in the external object's linkset. Calls can
use `NULL_KEY` for the linked-message `id` parameter. The `id` parameter is
transport metadata, not an authorization credential.

Every message has a pipe-delimited envelope:

```text
ANAFIN_API|1|<direction>|<operation>|<payload...>
```

| Direction | Sender | Purpose |
| --- | --- | --- |
| `CALL` | Application | Request an operation. |
| `EVENT` | Pairing script | Report an application event. |
| `ERROR` | Pairing script | Report an error. |

Fields are positional. Preserve empty fields when parsing, for example with
`llParseStringKeepNulls()`. UUIDs use their normal string form; amounts and
durations use decimal integer strings. Check the message number, envelope,
version, direction, and operation before handling an event.

For example, an application can request a pairing reset with:

```lsl
llMessageLinked(
    LINK_SET, MSG_ANAFIN_EXTERNAL_API,
    "ANAFIN_API|1|CALL|RESET", NULL_KEY
);
```

### Common operations

#### Select pairing mode

```text
ANAFIN_API|1|CALL|SET_PAIRING_MODE|<mode>
```

`mode` is `AUTO` or `MANUAL`. The pairing script saves the selection in
`pairing_mode`. Observe changes through `linkset_data`.

#### Register an application

```text
ANAFIN_API|1|CALL|REGISTER|<application>
```

`application` identifies the active application; the examples use `AFK` and
`PAYMENT`. The pairing script stores it in `pairing_application` and
announces it to Anafin. A different application replaces the previous
registration without changing the shared pairing approval.
When the active application changes, stop any interaction that belongs to
the previous registration. A payment awaiting acknowledgement still has an
unknown outcome.

#### Pair with a wearer

In `MANUAL` mode, the application starts a pairing attempt with:

```text
ANAFIN_API|1|CALL|PAIR|<wearer-UUID>
```

`wearer-UUID` is the avatar UUID of the person wearing the Anafin, not the
Anafin object's UUID. The application supplies a correct 36-character,
non-null wearer UUID. The pairing script seeks an Anafin worn by that avatar
and selects only an Anafin worn by the requested wearer. A call starts an
attempt; `PAIRED` indicates the persistent identity pairing is established.

Before an initial pairing, a valid manual request selects its wearer. After
pairing, a request for the same wearer starts/retries recovery; a different
wearer receives `INVALID_REQUEST` until the application sends `RESET`.
Applications must cancel active AFK interactions on disconnect. A payment
awaiting acknowledgement has an unknown outcome and must not be retried
automatically. Anafin retains approval after a runtime disconnect. If a
challenge is active when disconnection is detected, Anafin cancels it; a
challenge that times out first still follows the configured missed-answer
behavior.

An invalid call or a `PAIR` call while in `AUTO` produces
`INVALID_REQUEST` without replacing the current pairing.

Once paired, the adapter recovers the same wearer after Anafin reattaches
without another approval for the external object. Recovery timeouts retry
automatically in both modes. During recovery, `pairing_state` remains
`PAIRED` and `pairing_connected` remains `0` until liveness is restored.

#### Reset pairing

```text
ANAFIN_API|1|CALL|RESET
```

The pairing script clears its active connection, wearer/Owner snapshots, and
published pairing state, then generates a new pairing ID. In `AUTO` it
resumes searching; in `MANUAL` it waits for a new `PAIR` call. The new
identity requires approval. `RESET` does not send a clear message to Anafin:
the old approval remains saved until the wearer uses **Wipe Approvals**. The
old runtime connection and AFK peer are removed after Anafin detects more
than 20 seconds without valid traffic. An active challenge is cancelled when
that disconnection is detected; a challenge that times out first still
follows the configured missed-answer behavior.

An ordinary script reset, relogging, and reattachment preserve the pairing
identity and approval; startup reconnects only to the saved wearer. A copied
object is treated as a new external object and requires approval again.

#### Errors

```text
ANAFIN_API|1|ERROR|<operation>|<code>|<detail>
```

`operation` identifies the related API operation. `code` is stable and
machine-readable; `detail` is display-oriented text.

| Code | When it occurs | Application response |
| --- | --- | --- |
| `NOT_PAIRED` | A payment request or AFK result is sent without an active pairing. | Show the pairing status and wait for `PAIRED` with `pairing_connected=1` before making a new request. |
| `NOT_CONNECTED` | A payment request or AFK result is sent while the durable pairing is disconnected or recovering. | Keep the pairing displayed as `PAIRED`, show the connection as disconnected, and wait for `pairing_connected=1` before starting new work. |
| `INVALID_REQUEST` | A call has invalid fields, requests an unsupported operation or manual pairing in `AUTO` mode, or refers to an inactive AFK challenge. | Report the invalid request and correct the call. |
| `PAIRING_TIMEOUT` | A pairing confirmation does not complete in time. | Show that pairing timed out and read the current status. |

These errors describe conditions detected by the pairing script. A missing
payment acknowledgement does not identify a rejection reason: its outcome
remains unknown. Display unknown error codes as a generic failure.

### Asynchronous behavior

Linked-message delivery, request acceptance, and operation completion are
separate stages. Applications should handle status changes and errors
throughout an operation and present only outcomes supported by received
events. Monitor `pairing_connected` as well as `pairing_state`; when
`pairing_connected` becomes `0`, stop new requests and cancel any local AFK
interaction without changing the displayed pairing identity. Resume after
the connection is live again and the registered application is active.

## 5. Application operations

### AFK

The AFK application receives a challenge and decides how to present it to
the wearer.

#### Challenge event

```text
ANAFIN_API|1|EVENT|AFK_CHALLENGE|<nonce>|<answer-seconds>|<wearer-UUID>|<primary-owner-UUID>
```

`nonce` identifies the challenge and must be returned unchanged. The
application keeps one active challenge, presents its interaction, and
accepts an answer within the supplied time. `wearer-UUID` identifies the
wearer to whom the challenge is addressed; `primary-owner-UUID` identifies
the current Primary Owner.

#### Answer call

Return one result for the active nonce:

```text
ANAFIN_API|1|CALL|AFK_RESULT|<nonce>|CORRECT
ANAFIN_API|1|CALL|AFK_RESULT|<nonce>|WRONG
```

The result classifies the answer. Anafin applies its configured AFK behavior,
including any applicable payment. An answer result is not a payment result.
On timeout, stop accepting the answer and report the timeout as appropriate.
Stop the local challenge when pairing is lost or the operation fails.

### External payment

The payment application can request a payment to the configured Primary
Owner or a reduction of existing Debt.

#### Payment request

```text
ANAFIN_API|1|CALL|PAYMENT_REQUEST|<amount>
```

`amount` is a nonzero signed integer:

- A positive amount requests a payment in L$.
- A negative amount requests a Debt reduction of up to its absolute value;
  this does not transfer L$.

#### Acceptance event

```text
ANAFIN_API|1|EVENT|PAYMENT_ACCEPTED|<amount>
```

Display this event as **accepted for processing**. It is not confirmation
that money was transferred or Debt was reduced. Anafin's normal payment and
Debt rules determine the outcome.

Acceptance identifies a request by amount. A delayed acknowledgement can be
mistaken for a later request with the same amount.

### RLV status

Anafin owns its RLV policy. When an external connection is active, the
pairing script publishes Anafin's current detach policy in
`anafin_rlv_detach` and emits:

```text
ANAFIN_API|1|EVENT|RLV_STATUS|DETACH|<y or n>
```

`n` means Anafin currently applies the RLV detach lock; `y` means the detach
restriction is not applied. The event is read-only and does not change Anafin
or the viewer. The Linkset Data value becomes `UNKNOWN` when the pairing is
cleared. Applications should treat `UNKNOWN` and a lost pairing as stale
status.

## 6. Anafin remote HUD display API

The optional Anafin Remote Control HUD uses a public region-chat display interface.
It is separate from the external-pairing API.

### Channel

The display interface listens on a channel derived from the Anafin wearer's UUID:

```text
digest = llMD5String((string)owner, 0)
hash = abs(integer("0x" + first 8 characters of digest))
channel = -834657868 - (hash % 1000000000)
```

The remote object derives the channel from the selected avatar UUID, listens
for status traffic on that channel, and sends requests to the whole region on
the same channel. Anafin directs replies to the requesting object on that
channel.

### Authorization

A request is accepted only when the requesting object's owner is the Anafin
wearer, the persisted Primary Owner, or a persisted Trusted avatar. Other
objects receive no status reply or menu action.

Menu commands also follow their normal role restrictions. `OPEN_AUTOPAY` is
dispatched only for the same roles that can open Automatic Payments from the
Main Menu: the wearer when no Primary Owner is assigned, or the Primary Owner
or a Trusted avatar afterward. An otherwise authorized wearer who is denied
this command receives no menu action or `OPENED` reply.

### Requests

Requests use this envelope:

```text
ANAFIN_DISPLAY|3|<command>
```

| Command | Action |
| --- | --- |
| `STATUS` | Ask for the current display and payment status. |
| `OPEN_MENU` | Open the Anafin menu for the authorized requesting owner. |
| `OPEN_PAYMENTS` | Open the Payments menu for the authorized requesting owner. |
| `OPEN_AUTOPAY` | Open Auto Payments when the requesting owner has the corresponding Main Menu role. |

For example:

```lsl
llRegionSay(apiChannel, "ANAFIN_DISPLAY|3|STATUS");
```

The source directs one-off replies to the requesting object with
`llRegionSayTo()` on the owner-derived API channel. Status pushes are directed
to authorized avatars on that channel. `OPEN_MENU`, `OPEN_PAYMENTS`, and
`OPEN_AUTOPAY` receive:

```text
ANAFIN_DISPLAY|3|OPENED
```

This acknowledgement only confirms that the display interface dispatched the
menu request. It is not a status or payment result.

### Status reply and broadcast

`STATUS` replies and unsolicited status broadcasts use:

```text
ANAFIN_DISPLAY|3|STATUS|owner|enabled|debit|use_limit|limit|spent|tributes|debt|true_balance|balance_known|balance|rlv_detach|rlv_detected|display|payment_flash|last_payment
```

Fields are positional. Preserve empty fields and URL-decode
`last_payment` if it is displayed. The field contract is:

| Index | Field | Value |
| --- | --- | --- |
| 0 | Prefix | `ANAFIN_DISPLAY` |
| 1 | Protocol | `3` |
| 2 | Command | `STATUS` |
| 3 | Primary Owner | Owner UUID string, or `none` when no Owner is set |
| 4 | Payments enabled | `1` or `0` |
| 5 | Debit permission granted | `1` or `0` |
| 6 | Spending limit active | `1` or `0` |
| 7 | Spending limit | Linden Dollar integer string |
| 8 | Paid amount | Linden Dollar integer string |
| 9 | Tributes | Linden Dollar integer string |
| 10 | Debt | Linden Dollar integer string |
| 11 | True Balance enabled | `1` or `0` |
| 12 | Confirmed balance known | `1` or `0` |
| 13 | Confirmed balance | Linden Dollar integer string |
| 14 | RLV detach policy | `n` when the detach Lock is applied; `y` otherwise |
| 15 | RLV detected | `1` or `0` |
| 16 | Preferred display | The preferred summary text |
| 17 | Payment flash active | `1` or `0` |
| 18 | Last payment | URL-escaped payment or failure notice |

A status message is valid only when fields 0 through 2 have the expected
values and all fields required by the receiver are present. The source sends
status replies directly to the requesting object on the owner-derived API
channel. It also sends status updates on that channel to the wearer, Primary
Owner, and Trusted avatars.

Status fields describe the last confirmed or published state. Linked-message
delivery and Linden Dollar transfer results remain asynchronous. A
`STATUS` result with `debit=0`, `enabled=0`, or an unknown balance must not
be interpreted as a transfer failure or success.

## 7. Public examples

### AFK responder

The example demonstrates mode selection and manual pairing with a wearer
UUID, reads the shared status key, presents each `AFK_CHALLENGE`, and returns
`CORRECT` or `WRONG` with the active nonce. It handles timeouts, errors,
pairing changes, and a user-requested reset. When attached, it mirrors
Anafin's `RLV_STATUS|DETACH` event with its own viewer `@detach` command.

### Payment example

The example demonstrates mode selection and manual pairing with a wearer
UUID, reads the shared status keys, and offers signed payment and
Debt-reduction requests only while the connection is live and the application
is registered as `PAYMENT`. It shows acceptance as processing, reports
errors, and offers a pairing reset.
