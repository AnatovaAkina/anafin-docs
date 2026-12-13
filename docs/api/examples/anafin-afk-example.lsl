// Updated: 2026-12-12 10:40 UTC
/*
 * Anafin external API example: AFK responder
 *
 * Place this script and the Anafin pairing script in the same linkset.
 * Register as AFK, select a pairing mode, and pair with a wearer. When
 * Anafin sends a challenge, this example presents an arithmetic question
 * and returns the answer result through the linked-message API.
 *
 * Pairing API version 1:
 * Use llMessageLinked(LINK_SET, 1011, message, NULL_KEY). Messages use
 * ANAFIN_API|1|<CALL, EVENT or ERROR>|<operation>|<payload...>.
 *
 * Calls to the pairing script:
 *   CALL|REGISTER|AFK
 *   CALL|SET_PAIRING_MODE|<AUTO or MANUAL>
 *   CALL|PAIR|<wearer UUID>                  (MANUAL mode)
 *   CALL|RESET                            Clears pairing; approval is required again
 *   CALL|AFK_RESULT|<nonce>|<CORRECT or WRONG>
 *
 * Events and errors from the pairing script:
 *   EVENT|AFK_CHALLENGE|<nonce>|<seconds>|<wearer UUID>|<Primary Owner UUID>
 *   EVENT|RLV_STATUS|DETACH|<y or n>
 *   ERROR|<operation>|<code>|<detail>
 * Error codes include NOT_PAIRED, NOT_CONNECTED, INVALID_REQUEST and
 * PAIRING_TIMEOUT.
 * Return the challenge nonce unchanged before the supplied time expires.
 *
 * The pairing script is the sole writer of these Linkset Data keys:
 *   pairing_mode          AUTO or MANUAL
 *   pairing_state         Transient setup states, then persistent PAIRED
 *   pairing_application   Registered application, or empty
 *   pairing_wearer        Paired wearer UUID; retained while disconnected
 *   pairing_primary_owner Primary Owner UUID, or NULL_KEY
 *   pairing_connected     1 while liveness is current, otherwise 0
 * Read them at startup and on linkset_data changes. They are separate
 * snapshots and may be stale; PAIRED does not guarantee feature availability.
 * See external-api-developer-reference.md for the full contract.
 */

// API calls and events use a versioned, pipe-delimited envelope.
integer MSG_API = 1011;
integer dialogChannel;
integer answerChannel;
integer answerListen;
integer enteringWearer;
integer registrationConfirmed;
integer pending;
integer answer;
integer deadline;
integer attached;
string nonce;

// Pairing data is a shared snapshot; an empty value uses the supplied fallback.
string getPar(string name, string fallback)
{
    string value = llLinksetDataRead(name);
    if (value == "") return fallback;
    return value;
}

string connectionState()
{
    if (getPar("pairing_connected", "0") == "1") return "CONNECTED";
    return "DISCONNECTED";
}

integer wearerMenuLocked()
{
    return attached && getPar("anafin_rlv_detach", "UNKNOWN") == "n";
}

// Send an operation and its payload to the pairing script.
sendCall(string operation)
{
    llMessageLinked(LINK_SET, MSG_API, "ANAFIN_API|1|CALL|" + operation, NULL_KEY);
}

// Mirror Anafin's effective detach policy while this responder is attached.
mirrorDetachPolicy(string value)
{
    if (attached && (value == "y" || value == "n"))
    {
        llOwnerSay("@detach=" + value);
    }
}

// Stop listening for the current answer and return to the registration timer.
cancelChallenge()
{
    if (answerListen) llListenRemove(answerListen);
    answerListen = 0;
    pending = FALSE;
    nonce = "";
    llSetTimerEvent(10.0);
}

// Build an example question and prompt the addressed wearer.
startChallenge(string challengeNonce, integer answerSeconds, key wearer)
{
    integer left = 1 + (integer)llFrand(20.0);
    integer right = 1 + (integer)llFrand(20.0);
    string question;
    if ((integer)llFrand(2.0) == 0)
    {
        // Addition is one possible application-specific challenge.
        answer = left + right;
        question = (string)left + " + " + (string)right + " = ?";
    }
    else
    {
        // Keep subtraction answers nonnegative for this example.
        if (right > left)
        {
            integer swap = left;
            left = right;
            right = swap;
        }
        answer = left - right;
        question = (string)left + " - " + (string)right + " = ?";
    }

    // Keep the nonce and deadline for this challenge.
    nonce = challengeNonce;
    pending = TRUE;
    deadline = llGetUnixTime() + answerSeconds;
    answerChannel = -1000000 - (integer)llFrand(900000000.0);
    if (answerListen) llListenRemove(answerListen);
    answerListen = llListen(answerChannel, "", wearer, "");
    llTextBox(wearer, "AFK check: " + question, answerChannel);
    llSetTimerEvent(1.0);
}

default
{
    // Initialize local state and register the application.
    state_entry()
    {
        dialogChannel = -1000000 - (integer)llFrand(900000000.0);
        llListen(dialogChannel, "", llGetOwner(), "");
        answerListen = 0;
        pending = FALSE;
        attached = FALSE;
        enteringWearer = FALSE;
        registrationConfirmed = FALSE;
        nonce = "";
        attached = llGetAttached() != 0;
        if (attached)
        {
            mirrorDetachPolicy(getPar("anafin_rlv_detach", "UNKNOWN"));
        }
        // Retry registration in timer() until the pairing script publishes it.
        sendCall("REGISTER|AFK");
        llSetTimerEvent(10.0);
    }

    // Reinitialize when the object changes owner.
    changed(integer change)
    {
        if (change & CHANGED_OWNER) llResetScript();
    }

    // Apply the latest Anafin detach policy when the responder is attached.
    attach(key id)
    {
        attached = id != NULL_KEY;
        if (attached)
        {
            mirrorDetachPolicy(getPar("anafin_rlv_detach", "UNKNOWN"));
        }
    }

    // Only the object owner can open the pairing controls.
    touch_start(integer count)
    {
        if (llDetectedKey(0) == llGetOwner() && !wearerMenuLocked())
        {
            // Read the latest published state rather than keeping a local copy.
            llDialog(
                llGetOwner(),
                "\nAFK responder\n\nPairing: "
                + getPar("pairing_state", "") + "\nMode: "
                + getPar("pairing_mode", "")
                + "\nConnection: " + connectionState(),
                ["Auto", "Manual", "Pair", "Reset Pairing", "Close"],
                dialogChannel
            );
        }
    }

    // Handle wearer answers separately from the owner's pairing controls.
    listen(integer channel, string name, key id, string message)
    {
        // Return the active challenge nonce unchanged with the answer result.
        if (channel == answerChannel && pending)
        {
            if (getPar("pairing_connected", "0") != "1")
            {
                cancelChallenge();
                llOwnerSay("AFK answer not sent; Anafin is disconnected.");
                return;
            }
            string result = "WRONG";
            if (llStringTrim(message, STRING_TRIM) == (string)answer) result = "CORRECT";
            sendCall("AFK_RESULT|" + nonce + "|" + result);
            llOwnerSay("AFK answer sent to Anafin.");
            cancelChallenge();
            return;
        }
        if (channel != dialogChannel || id != llGetOwner()) return;
        if (wearerMenuLocked())
        {
            enteringWearer = FALSE;
            return;
        }
        if (enteringWearer)
        {
            // Submit the wearer UUID from the manual-pairing textbox.
            enteringWearer = FALSE;
            if (llStringLength(message) != 36) llOwnerSay("Enter a wearer UUID.");
            else sendCall("PAIR|" + message);
        }
        else if (message == "Auto") sendCall("SET_PAIRING_MODE|AUTO");
        else if (message == "Manual") sendCall("SET_PAIRING_MODE|MANUAL");
        else if (message == "Pair")
        {
            // A targeted pairing request is available in manual mode.
            if (getPar("pairing_mode", "") != "MANUAL")
                llOwnerSay("Select Manual mode before choosing a wearer.");
            else
            {
                // The next dialog-channel input is the target wearer UUID.
                enteringWearer = TRUE;
                llTextBox(llGetOwner(), "Enter the wearer's UUID:", dialogChannel);
            }
        }
        else if (message == "Reset Pairing") sendCall("RESET");
    }

    // Receive API challenge events and errors from the pairing script.
    link_message(integer sender, integer number, string message, key id)
    {
        // Keep empty fields so API payload positions remain stable.
        if (number != MSG_API) return;
        list fields = llParseStringKeepNulls(message, ["|"], []);
        if (llList2String(fields, 0) != "ANAFIN_API"
            || llList2String(fields, 1) != "1") return;
        if (llList2String(fields, 2) == "EVENT"
            && llList2String(fields, 3) == "AFK_CHALLENGE" && !pending)
        {
            // This example handles one challenge at a time.
            startChallenge(
                llList2String(fields, 4),
                (integer)llList2String(fields, 5),
                (key)llList2String(fields, 6)
            );
        }
        else if (llList2String(fields, 2) == "EVENT"
            && llList2String(fields, 3) == "RLV_STATUS"
            && llList2String(fields, 4) == "DETACH")
        {
            mirrorDetachPolicy(llList2String(fields, 5));
        }
        else if (llList2String(fields, 2) == "ERROR")
        {
            // The detail field is intended for display.
            llOwnerSay("Anafin: " + llList2String(fields, 5));
        }
    }

    // React when shared pairing status or application registration changes.
    linkset_data(integer action, string name, string value)
    {
        if (!pending) return;
        if (action == LINKSETDATA_UPDATE)
        {
            if (name != "pairing_state" && name != "pairing_application"
                && name != "pairing_connected") return;
        }
        else if (action != LINKSETDATA_RESET && action != LINKSETDATA_MULTIDELETE) return;
        if (llLinksetDataRead("pairing_state") == "PAIRED"
            && llLinksetDataRead("pairing_application") == "AFK"
            && llLinksetDataRead("pairing_connected") == "1") return;

        cancelChallenge();
        llOwnerSay("AFK challenge cancelled.");
    }

    // Expire unanswered challenges and confirm the startup registration.
    timer()
    {
        if (pending && llGetUnixTime() >= deadline)
        {
            // Stop accepting answers once the supplied time has elapsed.
            cancelChallenge();
            llOwnerSay("AFK check timed out.");
        }
        if (!registrationConfirmed)
        {
            // Registration can race with startup of the pairing script.
            if (getPar("pairing_application", "") == "AFK")
                registrationConfirmed = TRUE;
            else sendCall("REGISTER|AFK");
        }
    }
}
