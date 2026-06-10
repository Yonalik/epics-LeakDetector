#!../../bin/linux-x86_64/ft232h

dbLoadDatabase("../../dbd/softIoc.dbd")
softIoc_registerRecordDeviceDriver(pdbbase)

dbLoadRecords("../../db/ft232h.db")

iocInit()
