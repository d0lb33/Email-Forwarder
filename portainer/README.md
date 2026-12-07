# Forward Yahoo Mail to Proton on Unraid

This Portainer stack watches Yahoo's Inbox with IMAP IDLE and sends copies of new messages to your Proton address. It uses Gmail for outbound delivery when Gmail is configured and Yahoo SMTP otherwise. It preserves HTML and attachments. The first successful start records the current inbox position. Use [Proton Easy Switch](https://proton.me/support/switch-from-yahoo-to-proton) for older mail.

## Set up

1. Create a dedicated app password in [Yahoo Account Security](https://login.yahoo.com/account/security). Choose **External connections → Create app password**. [Yahoo instructions](https://help.yahoo.com/kb/SLN15241.html)
2. Run [setup-account.sh](./setup-account.sh) as root on Unraid. Enter the Yahoo address, Proton destination, and Yahoo app password in the local prompts. The password prompt hides your input. The helper prepares a private account file and a persistent state directory on the cache drive. If your pool has a different name, adjust the paths in both files.
3. In Portainer, choose **Stacks → Add stack**. Name it `yahoo-proton-forwarder`, then upload [compose.yaml](./compose.yaml) and deploy. The stack reads the account file as a read-only mount. It publishes no ports. [Portainer instructions](https://docs.portainer.io/user/docker/stacks/add)
4. Open the container logs. On first deployment, wait for **Yahoo IMAP and outbound SMTP authenticated. Ready for new INBOX mail.** Send a test email to Yahoo from a different account, then check your Proton Inbox or Spam folder.

## Send through Gmail

1. Enable 2-Step Verification on your personal Google Account and create a dedicated [app password](https://myaccount.google.com/apppasswords). [Google instructions](https://support.google.com/accounts/answer/185833)
2. Run [setup-gmail.sh](./setup-gmail.sh) as root on Unraid. Enter your Gmail address and app password at its hidden prompt. If an earlier rejection notice gave you a Yahoo Inbox UID, enter it at the optional replay prompt to try that message once through Gmail. The helper stores the Gmail settings in the private state directory.
3. In Portainer, use **Pull and redeploy** on the existing stack. Look for **Using smtp.gmail.com for outbound mail.** The existing inbox position is reused. Confirm receipt of a new test message with an attachment in Proton.

## Operation

Keep the state directory across stack updates. The forwarder reads Yahoo's Inbox without changing message flags. If the outbound server refuses an oversized message or returns a permanent message-data error, the forwarder saves the original as an `.eml` file and the server reply as a `.json` file in `/mnt/cache/appdata/yahoo-proton-forwarder/state/rejected/`. The stack then sends a short notice with the archive filename. The cursor advances only after the outbound server accepts the forward or the notice. Other delivery errors retry the pending message on the next poll. Interrupted SMTP connections can occasionally produce a duplicate. Keep the private rejection files out of shared directories and public backups.

After Yahoo accepts the IDLE request, the log shows **Yahoo IMAP IDLE is active**. The forwarder logs when an IDLE notification triggers a check. It also checks after 60 seconds without a notification and logs if that check finds new mail. If Yahoo omits the IDLE capability or declines the IDLE request, the forwarder checks every 90 seconds.

Each forwarded message starts with the original sender, date, subject, and reply address when available. For forwards sent through Gmail, Proton's Reply button uses the original reply address or the original sender when there is no explicit reply address. For forwards sent through Yahoo SMTP, use the reply address in the forwarding block. In HTML email, the address is a link that opens a new draft with the recipient and subject filled in.

The account file holds the Yahoo app password and is readable by the service user and by Unraid root. Keep it out of shared directories and public backups. To rotate the password, run the helper with the same addresses, recreate the container, and revoke the old password in Yahoo. Stop the stack and revoke the app password to disable forwarding.

The stack reads Yahoo's Inbox. Messages filtered into other folders require a separate import or rule.
