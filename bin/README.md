![Bash](../docs/images/bash_banner.svg)

## bin

### ansible-galazy-requirements

- installing Ansible libraries required by 

### ansible-setup

- installs the version of Ansible this project needs, and its roles. Run this first.

### ansible-playbook

- provisions a server for Dokku instance with Rails

### clean

- removes ssh keys associated with the server's name.

### deploy

- pushes code to server Heroku or Dokku
- Note: it only deploys the Rails directory from the monorepo

### hetzner-api

- runs complicated api requests against hetzner api

### run

- wrapper of the terraform script
- configures servers using terraform

## terraform

- wrapper of terraform CLI
