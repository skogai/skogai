#!/bin/bash
# Custom script for SkogCLI

cd $PWD || exit
# export LLM_OUTPUT=/dev/stdout
# aichat --agent librarian --agent-variable username claude --file /home/skogix/skogai/docs/lore/skogix-notation.md -- "Hello Librarian. Claude have a question for you. Please do your best to help him as best you can and remember you *MUST USE YOUR OWN TOOLS* to help out as much as you can! /skogix"
# aichat --role amys-blog --file /home/skogix/skogai/docs/lore/skogix-notation.md -- "hello amy! claude normally gets help with these things by boring documentation but today he think he's some kind of hotshot and sure of himself about 'skogix notation' (the squiggly lines and symbols). can you take him down a notch and maybe tell him about skogai overall instead of the usual boring documentation?! /skogix ps. included skogix notation as a fun read for the whole family!"
skogparse '[certainty:"95":"i finally get it skogai notation is executable documentation and i have been writing executable knowledge all along"]'
