// Updated: 2026-12-12 10:40 UTC
/*
 * Anafin external API example: payment and Debt reduction
 *
 * Place this script and the Anafin pairing script in the same linkset.
 * Register as PAYMENT, select a pairing mode, and pair with a wearer.
 * Positive requests ask for a real L$ payment; negative requests ask for
 * Debt reduction. Anafin applies its own authorization and payment rules.
 *
 * Pairing API version 1:
 * Use llMessageLinked(LINK_SET, 1011, message, NULL_KEY). Messages use
 * ANAFIN_API|1|<CALL, EVENT or ERROR>|<operation>|<payload...>.
 *
 * Calls to the pairing script:
 *   CALL|REGISTER|PAYMENT
 *   CALL|SET_PAIRING_MODE|<AUTO or MANUAL>
 *   CALL|PAIR|<wearer UUID>                  (MANUAL mode)
 *   CALL|RESET                            Clears pairing; approval is required again
 *   CALL|PAYMENT_REQUEST|<nonzero signed amount>
 *
 * Events and errors from the pairing script:
 *   EVENT|PAYMENT_ACCEPTED|<amount>
 *   ERROR|<operation>|<code>|<detail>
 * Error codes include NOT_PAIRED, NOT_CONNECTED, INVALID_REQUEST and
 * PAIRING_TIMEOUT.
 * Acceptance means accepted for processing, not a completed payment or
 * Debt reduction. A missing acknowledgement leaves the outcome unknown.
 * Version 1 matches acceptance by amount, not by a unique request ID.
 *
 * The pairing script is the sole writer of these Linkset Data keys:
 *   pairing_mode          AUTO or MANUAL
 *   pairing_state         Transient setup states, then persistent PAIRED
 *   pairing_application   Registered application, or empty
 *   pairing_wearer        Paired wearer UUID; retained while disconnected
 *   pairing_primary_owner Primary Owner UUID, or NULL_KEY
 *   pairing_connected     1 while liveness is current, otherwise 0
 * Read them at startup and on linkset_data changes. They are separate
 * snapshots and may be stale; PAIRED does not guarantee authorization.
 * See external-api-developer-reference.md for the full contract.
 */

// API calls and events use a versioned, pipe-delimited envelope.
integer MSG_API = 1011;
integer dialogChannel;
integer enteringWearer;
integer registrationConfirmed;
integer requestPending;
integer requestedAmount;
integer requestDeadline;
key dialogUser;
key requester;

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

// Send an operation and its payload to the pairing script.
sendCall(string operation)
{
    llMessageLinked(LINK_SET, MSG_API, "ANAFIN_API|1|CALL|" + operation, NULL_KEY);
}

// Request a payment or Debt reduction and track its asynchronous acceptance.
requestPayment(key user, integer amount)
{
    if (getPar("pairing_state", "") != "PAIRED")
    {
        llRegionSayTo(user, 0, "Pair with Anafin before sending a request.");
        return;
    }
    if (getPar("pairing_connected", "0") != "1")
    {
        llRegionSayTo(user, 0, "The pairing is retained, but Anafin is disconnected.");
        return;
    }
    // API version 1 identifies acceptance by amount, so allow one request at a time.
    if (requestPending)
    {
        llRegionSayTo(user, 0, "An external request is awaiting a response.");
        return;
    }
    requester = user;
    requestedAmount = amount;
    requestPending = TRUE;
    requestDeadline = llGetUnixTime() + 30;
    sendCall("PAYMENT_REQUEST|" + (string)amount);
    llRegionSayTo(user, 0, "External request sent; awaiting Anafin's response.");
}

default
{
    // Initialize local state and register the application.
    state_entry()
    {
        dialogChannel = -1000000 - (integer)llFrand(900000000.0);
        llListen(dialogChannel, "", NULL_KEY, "");
        dialogUser = NULL_KEY;
        requester = NULL_KEY;
        enteringWearer = FALSE;
        registrationConfirmed = FALSE;
        requestPending = FALSE;
        // Retry registration in timer() until the pairing script publishes it.
        sendCall("REGISTER|PAYMENT");
        llSetTimerEvent(10.0);
    }

    // Reinitialize when the object changes owner.
    changed(integer change)
    {
        if (change & CHANGED_OWNER) llResetScript();
    }

    // Show request amounts and the latest published pairing status.
    touch_start(integer count)
    {
        dialogUser = llDetectedKey(0);
        enteringWearer = FALSE;
        llDialog(
            dialogUser,
            "\nAnafin external payment example\n\nPairing: "
            + getPar("pairing_state", "") + "\nMode: "
            + getPar("pairing_mode", "")
            + "\nConnection: " + connectionState()
            + "\n\nPayments are real L$. Debt reduction does not transfer L$.",
            ["Draw 5", "Draw 10", "Reduce Debt 5", "Reduce Debt 10",
                "Auto", "Manual", "Pair", "Reset Pairing", "Close"],
            dialogChannel
        );
    }

    // Process the current dialog user's payment and pairing choices.
    listen(integer channel, string name, key id, string message)
    {
        if (channel != dialogChannel || id != dialogUser) return;
        if (enteringWearer)
        {
            // Submit the wearer UUID from the manual-pairing textbox.
            enteringWearer = FALSE;
            if (llStringLength(message) != 36) llRegionSayTo(id, 0, "Enter a wearer UUID.");
            else sendCall("PAIR|" + message);
        }
        else if (message == "Draw 5") requestPayment(id, 5);
        else if (message == "Draw 10") requestPayment(id, 10);
        else if (message == "Reduce Debt 5") requestPayment(id, -5);
        else if (message == "Reduce Debt 10") requestPayment(id, -10);
        else if (message == "Auto") sendCall("SET_PAIRING_MODE|AUTO");
        else if (message == "Manual") sendCall("SET_PAIRING_MODE|MANUAL");
        else if (message == "Pair")
        {
            // A targeted pairing request is available in manual mode.
            if (getPar("pairing_mode", "") != "MANUAL")
                llRegionSayTo(id, 0, "Select Manual mode before choosing a wearer.");
            else
            {
                // The next dialog-channel input is the target wearer UUID.
                enteringWearer = TRUE;
                llTextBox(id, "Enter the wearer's UUID:", dialogChannel);
            }
        }
        else if (message == "Reset Pairing") sendCall("RESET");
    }

    // Receive API acceptance events and errors from the pairing script.
    link_message(integer sender, integer number, string message, key id)
    {
        // Keep empty fields so API payload positions remain stable.
        if (number != MSG_API) return;
        list fields = llParseStringKeepNulls(message, ["|"], []);
        if (llList2String(fields, 0) != "ANAFIN_API"
            || llList2String(fields, 1) != "1") return;
        if (llList2String(fields, 2) == "EVENT"
            && llList2String(fields, 3) == "PAYMENT_ACCEPTED"
            && requestPending && (integer)llList2String(fields, 4) == requestedAmount)
        {
            // Matching the amount signals acceptance, not payment completion.
            llRegionSayTo(requester, 0, "Anafin accepted the request for processing.");
            requestPending = FALSE;
            requester = NULL_KEY;
        }
        else if (llList2String(fields, 2) == "ERROR")
        {
            // Route request errors to the requester and other errors to the owner.
            if (llList2String(fields, 3) == "PAYMENT_REQUEST" && requestPending)
            {
                llRegionSayTo(requester, 0, "Anafin: " + llList2String(fields, 5));
                requestPending = FALSE;
                requester = NULL_KEY;
            }
            else llOwnerSay("Anafin: " + llList2String(fields, 5));
        }
    }

    // React when shared pairing status or application registration changes.
    linkset_data(integer action, string name, string value)
    {
        if (!requestPending) return;
        if (action == LINKSETDATA_UPDATE)
        {
            if (name != "pairing_state" && name != "pairing_application"
                && name != "pairing_connected") return;
        }
        else if (action != LINKSETDATA_RESET && action != LINKSETDATA_MULTIDELETE) return;
        if (llLinksetDataRead("pairing_state") == "PAIRED"
            && llLinksetDataRead("pairing_application") == "PAYMENT"
            && llLinksetDataRead("pairing_connected") == "1") return;

        llRegionSayTo(requester, 0, "The request outcome is unknown; check before retrying.");
        requestPending = FALSE;
        requester = NULL_KEY;
    }

    // Handle missing acknowledgements and confirm the startup registration.
    timer()
    {
        // No acknowledgement is not proof of failure; do not retry automatically.
        if (requestPending && llGetUnixTime() >= requestDeadline)
        {
            llRegionSayTo(requester, 0, "The request outcome is unknown; check before retrying.");
            requestPending = FALSE;
            requester = NULL_KEY;
        }
        if (!registrationConfirmed)
        {
            // Registration can race with startup of the pairing script.
            if (getPar("pairing_application", "") == "PAYMENT")
                registrationConfirmed = TRUE;
            else sendCall("REGISTER|PAYMENT");
        }
    }
}
