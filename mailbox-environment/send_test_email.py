# this is just to send a test email to the local SMTP server to verify that it is working correctly.
# smtplib is a built-in Python library that implements the Simple Mail Transfer Protocol (SMTP), which is the standard protocol for sending email messages over the Internet. 
# It provides a simple interface for sending email messages from a Python application.
import smtplib
from email.message import EmailMessage

# this just creates a new email message with the specified sender, recipient, subject, and content. The EmailMessage class is part of the email module in Python's standard library, which provides a convenient way to create and manipulate email messages.
msg = EmailMessage()
msg["From"] = "employee@sanitationcompany.local"
msg["To"] = "boss@sanitationcompany.local"
msg["Subject"] = "Test Email - mailbox proof"
msg.set_content("This is just a test email sent through our simulated company mail server." )

# this is what actually sends the email message to the local SMTP server running on localhost (the same machine) on port 25. The smtplib.SMTP class is used to create a connection to the SMTP server, and the send_message method is called to send the email message. The with statement ensures that the connection is properly closed after the email is sent.
with smtplib.SMTP("localhost", 25) as smtp:
    smtp.send_message(msg)

print("Test email sent successfully.")