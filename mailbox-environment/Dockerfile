# this Dockerfile is used to create a Docker image for the mailbox server application. It uses the official Python 3.11 slim image as the base image, sets the working directory to /app, copies the requirements.txt file into the container, 
# installs the required Python packages, copies the rest of the application code into the container, 
# and finally sets the command to run the mailbox_server.py script when the container starts.
FROM python:3.11-slim
# WORKDIR means "working directory". It sets the working directory inside the container to /app. This means that any subsequent commands (like COPY, RUN, CMD) will be executed in this directory.
WORKDIR /app
# COPY is just a command that copies files from the host machine (where the Docker build is being run) into the Docker image. In this case, it copies the requirements.txt file from the current directory on the host machine into the /app directory in the Docker image.
COPY requirements.txt .
# RUN is a command that executes a command in the shell inside the Docker image.
# In this case, it runs pip install to install the Python packages listed in requirements.txt. The --no-cache-dir option is used to prevent pip from caching the downloaded packages, which helps reduce the size of the Docker image.
RUN pip install --no-cache-dir -r requirements.txt
COPY . .

# CMD is a command that specifies the default command to run when a container is started from the Docker image. 
# In this case, it runs the mailserver.py script using Python. This means that when you start a container from this image, it will automatically start the mailbox server application.
CMD ["python", "mailserver.py"]