# Bunch of ansible scripts to build software on other OSes

A small set of scripts I use to build software on Windows and MACOSX.
The Mac OSX is a pre-existing box I have, where as the VM gets provisioned
out of a downloaded Win11 ISO, in a fully unattended way.

This won't work in your environment, but there are some reusable ideas
around provisioning Windows VMs and install Visual Studio and other
software in a fully automatic way.

## Prerequisites

- Ansible >= 2.16
- Python 3
- `ansible-lint` and `yamllint` (for linting)

## Commands

Run `make help` to see all available targets.
