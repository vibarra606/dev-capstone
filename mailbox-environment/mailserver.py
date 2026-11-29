import asyncio
from aiosmtpd.controller import Controller
# this is a Python library/package the implements the SMTP protocol (twhich is the actual network protocol email servers use to send and receive email messages).
# It is used to create an SMTP server that can receive emails and process them in a Python application.


# this is the main class that handles incoming email messages. It defines a method handle_DATA that is called when an email message is received. The method writes the message to a file and prints a message to the console.
class MailboxHandler:
    # this method is called when an email message is received. It takes the server, session, and envelope as arguments. The envelope contains the email message and its metadata (sender, recipients, etc.). The method writes the message to a file and prints a message to the console.
    async def handle_DATA(self, server, session, envelope):
        with open("/mailbox-data/inbox.eml", "a") as f:
            # this line writes a header to the file indicating the sender and recipients of the email message. The envelope.mail_from attribute contains the sender's email address, and the envelope.rcpt_tos attribute contains a list of recipient email addresses.
            f.write(f"=== New message from {envelope.mail_from} to {envelope.rcpt_tos} ===\n")
            # this line writes the content of the email message to the file. The envelope.content attribute contains the raw bytes of the email message, which are decoded to a UTF-8 string. The errors="replace" argument ensures that any invalid byte sequences are replaced with a placeholder character.
            f.write(envelope.content.decode("utf8", errors="replace"))
            # this line writes two newline characters to the file to separate the current message from any subsequent messages.
            f.write("\n\n")
        # this line just prints a message to the console indicating that a new email message has been received, along with the sender and recipients. The flush=True argument ensures that the output is immediately written to the console.
        print(f"[mailbox] Received message from {envelope.mail_from} to {envelope.rcpt_tos}", flush=True)
        return "250 Message accepted for delivery"

# this is what runs the SMTP server. It creates an instance of the MailboxHandler class and passes it to the Controller class, which manages the server's lifecycle. The server listens on all network interfaces (0.0.0.0) on port 25.
# The asyncio.get_event_loop().run_forever() call starts the event loop, which handles incoming connections and messages. The try-except block allows the server to be stopped gracefully with a keyboard interrupt (Ctrl+C).
if __name__ == "__main__":
    handler = MailboxHandler()
    controller = Controller(handler, hostname="0.0.0.0", port=25)
    controller.start()
    print("[mailbox] SMTP server listening on port 25...", flush=True)
    # this line starts the event loop, which handles incoming connections and messages. The try-except block allows the server to be stopped gracefully with a keyboard interrupt (Ctrl+C).
    try:
        asyncio.get_event_loop().run_forever()
    except KeyboardInterrupt:
        pass
    finally:
        controller.stop()
# this line stops the server when the program is terminated. The controller.stop() method shuts down the server and releases any resources it was using.

#this file is the python script that runs the SMTP server. It uses the aiosmtpd library to create an asynchronous SMTP server that listens for incoming email messages and processes them using the MailboxHandler class. The server writes received messages to a file and prints a message to the console for each received message.
# we need this for the mailbox-environment to run the SMTP server and handle incoming email messages. It is a crucial component of the mailbox-environment, as it allows the system to receive and process emails, which can then be used for testing or other purposes.
# it is what's going to be running in the mailbox-environment container, and it is what will be receiving the emails sent from the email-sender container.