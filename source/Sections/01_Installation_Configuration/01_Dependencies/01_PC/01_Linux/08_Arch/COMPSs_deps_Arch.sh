#!/usr/bin/env bash

sudo pacman -S --needed jdk21-openjdk graphviz xdg-utils libtool automake autoconf base-devel \
                        boost libxml2 python python-pip gcc gcc-fortran gmp flex bison texinfo tcsh
# Note: the papi package, needed to enable hardware counters tracing, is not available
# in the official Arch Linux repositories
sudo wget https://services.gradle.org/distributions/gradle-8.14.2-bin.zip -O /opt/gradle-8.14.2-bin.zip
sudo unzip /opt/gradle-8.14.2-bin.zip -d /opt
export JAVA_HOME=$(dirname $(dirname $(readlink -f $(which javac))))
echo "export JAVA_HOME=${JAVA_HOME}" >> ~/.bashrc
echo 'export GRADLE_HOME=/opt/gradle-8.14.2' >> ~/.bashrc
export GRADLE_HOME=/opt/gradle-8.14.2
echo 'export PATH=/opt/gradle-8.14.2/bin:$PATH' >> ~/.bashrc
export PATH=/opt/gradle-8.14.2/bin:$PATH
