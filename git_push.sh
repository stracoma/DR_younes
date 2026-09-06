#!/bin/bash
echo -n "commit ? "
read commit
nom='$commit'
git add .
git commit -m $nom
git push
echo 'fait'

