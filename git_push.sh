#!/bin/bash
echo -n "commit ? "
read -r commit
git add .
git commit -m "$commit"

if git push; then
    echo "fait"
else
    echo "échec"
fi
