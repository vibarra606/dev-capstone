# this is just to send a test email to the local SMTP server to verify that it is working correctly.
# smtplib is a built-in Python library that implements the Simple Mail Transfer Protocol (SMTP), which is the standard protocol for sending email messages over the Internet. 
# It provides a simple interface for sending email messages from a Python application.
import smtplib
import dkim 
# ^ dkim is a Python library/package that implements the DKIM (DomainKeys Identified Mail) protocol, which is an email authentication method designed to detect forged sender addresses in emails.
# we are adding this because we want to sign the test email with DKIM, which will help to ensure that the email message is not tampered with during transit and that it is indeed sent from the claimed domain.
from email.message import EmailMessage

# this just creates a new email message with the specified sender, recipient, subject, and content. The EmailMessage class is part of the email module in Python's standard library, which provides a convenient way to create and manipulate email messages.
msg = EmailMessage()
msg["From"] = "employee@sanitationcompany.local"
msg["To"] = "boss@sanitationcompany.local"
msg["Subject"] = "Test Email - DKIM signed"
msg.set_content("This is a DKIM-signed test email from our simulated company mail server." )

# sign the email with DKIM
with open("dkim-private.pem", "rb") as key_file:
    dkim_private_key = key_file.read()
# the dkim.sign() function is used to sign the email message with the DKIM private key. The function takes the email message as bytes, the domain name, the selector, and the private key as arguments, and returns the DKIM signature as bytes.
# this is what actually signs the email message with DKIM, which will help to ensure that the email message is not tampered with during transit and that it is indeed sent from the claimed domain.

signature = dkim.sign(
    message=msg.as_bytes(),
    selector=b"mail",
    domain=b"sanitationcompany.local",
    privkey=dkim_private_key,
)
# dkim_private_key is the private key that is used to sign the email message. It is read from a file called "dkim-private.pem", which should contain the private key in PEM format. The private key is used to generate the DKIM signature, which is then added to the email message as a header.
# the DKIM signature is added to the email message as a header. The signature is decoded to a UTF-8 string and added to the email message using the add_header() method. The "DKIM-Signature" header is used to indicate that the email message has been signed with DKIM, and it contains the DKIM signature as its value.

signed_message = signature + msg.as_bytes()
# ^ this is just concatenating the DKIM signature and the email message as bytes. The signed message is then sent to the local SMTP server running on localhost (the same machine) on port 25.

# this is what actually sends the email message to the local SMTP server running on localhost (the same machine) on port 25. The smtplib.SMTP class is used to create a connection to the SMTP server, and the send_message method is called to send the email message. The with statement ensures that the connection is properly closed after the email is sent.
with smtplib.SMTP("localhost", 25) as smtp:
    smtp.sendmail("employee@sanitationcompany.local", ["boss@sanitationcompany.local"], signed_message)

print("Test email sent successfully.")