# TRS-80 SMB Script Running

Running scripts from SMB in the TRS-80 can be very finicky.
Here are few things to remember.

 - Power the TRS-IO first
 - Ensure WiFi and SMB are working (check the LEDs on the TRS-IO after pressing the button in the corner. First flash: WiFi, Second flash: SMB)
 - If SMB doesn't mount, go to web interface (http://trs-io.local) and change the username (just remove a letter). Save. Put back the letter. Re-Save. It should now mount.
 - Make sure your SMB has 'Access ALL' permissions for EVERYONE (otherwise LDOS won't load). Don't put any special character in your SMB share. Don't nest your SMB share. All files at the root.
 - If everything is right, you should see 3 orange LEDs on the TRS-IO (otherwise, restart it. I haven't figure it out how to do this consistently)
 - Put the files from SMBShare in the SMB Share
 - Boot on FreHD using the following code (https://github.com/apuder/TRS-IO/issues/23#issuecomment-615363021)

 ```
 10 POKE 16912,56:OUT 236,56
 20 OUT 197,3
 30 IF INP(196)<>254 THEN STOP
 40 FOR I=0 TO 255:POKE 20480+I,INP(196):NEXT

 RUN
 SYSTEM
 /20480
 ```
 - FreHD should boot. It's possible to have a "Waiting for TRS-IO Ready....". Usually it means not all 3 LEDs are orange on the TRS-IO. Not sure how to fix this at the moment.
 - Select 'ldos3'
 - Once loaded, you can import scripts
```
IMPORT2 MATRIX.CMD MATRIX/CMD

MATRIX
```

Here, the scripts have been compiled with z88 (https://github.com/z88dk/z88dk/releases) with the following command (zcc have been added to the PATH before):

```
zcc +trs80 -subtype=disk -create-app -pragma-define:CLIB_FOPEN_MAX=0 -pragma-define:CRT_ENABLE_STDIO=0 -pragma-define:CRT_ENABLE_COMMANDLINE=1 -pragma-define:CRT_COMMANDLINE_REDIRECTION=0 -o matrix matrix.c
```

Then the .cmd file is copied to the SMB share. It is possible to re-import it directly, no need to restart the TRS-IO or the TRS-80.

