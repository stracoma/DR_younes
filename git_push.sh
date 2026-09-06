#!/bin/bash
echo -n "commit ? "
read -r commit
git add .
git commit -m "$commit"
git push
echo 'fait'
