#!/bin/bash
ss -tulp | grep "$1"
