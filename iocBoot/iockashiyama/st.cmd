#!../../bin/linux-x86_64/kashiyama

< envPaths

epicsEnvSet("STREAM_PROTOCOL_PATH", "$(TOP)/db")

epicsEnvSet("PORT", "KASHI")
epicsEnvSet("TTY", "/dev/kashiyama_pump")
epicsEnvSet("P", "KASHI:")

cd "${TOP}"

## Register all support components
dbLoadDatabase "dbd/kashiyama.dbd"
kashiyama_registerRecordDeviceDriver pdbbase


## ------------------------------------------------------------
## Kashiyama pump serial port
## FTDI adapter: /dev/kashiyama_pump
## Protocol: Modbus RTU, 9600, 8E1
## ------------------------------------------------------------
drvAsynSerialPortConfigure("$(PORT)", "$(TTY)", 0, 0, 0)

asynSetOption("$(PORT)", 0, "baud", "9600")
asynSetOption("$(PORT)", 0, "bits", "8")
asynSetOption("$(PORT)", 0, "parity", "even")
asynSetOption("$(PORT)", 0, "stop", "1")
asynSetOption("$(PORT)", 0, "clocal", "Y")
asynSetOption("$(PORT)", 0, "crtscts", "N")

asynSetTraceMask("$(PORT)", 0, 0x1)


## ------------------------------------------------------------
## MKS 974 pressure gauge serial port
## CP210x adapter: /dev/mks_pressure
## Protocol: ASCII, 9600, 8N1
## ------------------------------------------------------------
drvAsynSerialPortConfigure("MKS", "/dev/mks_pressure", 0, 0, 0)

asynSetOption("MKS", 0, "baud", "9600")
asynSetOption("MKS", 0, "bits", "8")
asynSetOption("MKS", 0, "parity", "none")
asynSetOption("MKS", 0, "stop", "1")
asynSetOption("MKS", 0, "clocal", "Y")
asynSetOption("MKS", 0, "crtscts", "N")

asynSetTraceMask("MKS", 0, 0x1)


## ------------------------------------------------------------
## Load records
## ------------------------------------------------------------
dbLoadRecords("db/kashiyama.db", "P=$(P),PORT=$(PORT)")
dbLoadRecords("db/mks974.db", "P=MKS:,PORT=MKS")
dbLoadRecords("db/kashiyama.db", "P=$(P),PORT=$(PORT)")
dbLoadRecords("db/mks974.db", "P=MKS:,PORT=MKS")
dbLoadRecords("db/ft232h.db")


iocInit
