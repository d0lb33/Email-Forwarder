# Forward Yahoo Mail to Proton on Unraid

This Portainer stack watches Yahoo's Inbox with IMAP IDLE and sends copies of new messages to your Proton address through Yahoo SMTP. It preserves HTML and attachments. The first successful start records the current inbox position. Use [Proton Easy Switch](https://proton.me/support/switch-from-yahoo-to-proton) for older mail.

## Set up

1. Create a dedicated app password in [Yahoo Account Security](https://login.yahoo.com/account/security). Choose **External connections → Create app password**. [Yahoo instructions](https://help.yahoo.com/kb/SLN15241.html)
2. Run [setup-account.sh](./setup-account.sh) as root on Unraid. Enter the Yahoo address, Proton destination, and Yahoo app password in the local prompts. The password prompt hides your input. The helper prepares a private account file and a persistent state directory on the cache drive. If your pool has a different name, adjust the paths in both files.
3. In Portainer, choose **Stacks → Add stack**. Name it `yahoo-proton-forwarder`, then upload [compose.yaml](./compose.yaml) and deploy. The stack reads the account file as a read-only mount. It publishes no ports. [Portainer instructions](https://docs.portainer.io/user/docker/stacks/add)
4. Open the container logs. On first deployment, wait for **Yahoo IMAP and SMTP authenticated. Ready for new INBOX mail.** Send a test email to Yahoo from a different account, then check your Proton Inbox or Spam folder.

## Operation

Keep the state directory across stack updates. The forwarder reads Yahoo's Inbox without changing message flags. If Yahoo rejects an oversized message with SMTP 552 or rejects a message during SMTP submission with 554, the forwarder sends a short notice and leaves the original in Yahoo. The cursor advances only after Yahoo accepts the forward or the notice. Other delivery errors retry the pending message on the next poll. Interrupted SMTP connections can occasionally produce a duplicate. Account credentials and message contents stay out of application logs.

The forwarder checks for missed messages every five minutes while using IMAP IDLE. If Yahoo omits the IDLE capability or declines the IDLE request, the forwarder checks every 90 seconds.

Each forwarded message starts with the original sender, date, subject, and reply address when available. In HTML email, the reply address is a link that opens a new draft with the recipient and subject filled in. You can also copy the address into a new Proton message. Proton's built-in Reply button still addresses the forward's sender, your Yahoo account.

The account file holds the Yahoo app password and is readable by the service user and by Unraid root. Keep it out of shared directories and public backups. To rotate the password, run the helper with the same addresses, recreate the container, and revoke the old password in Yahoo. Stop the stack and revoke the app password to disable forwarding.

The stack reads Yahoo's Inbox. Messages filtered into other folders require a separate import or rule.
