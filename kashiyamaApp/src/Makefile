TOP=../..

include $(TOP)/configure/CONFIG
#----------------------------------------
#  ADD MACRO DEFINITIONS AFTER THIS LINE
#=============================

#=============================
# Build the IOC application

PROD_IOC = kashiyama
# kashiyama.dbd will be created and installed
DBD += kashiyama.dbd

# kashiyama.dbd will be made up from these files:
kashiyama_DBD += base.dbd
kashiyama_DBD += asyn.dbd
kashiyama_DBD += drvAsynSerialPort.dbd
kashiyama_DBD += stream-base.dbd
kashiyama_DBD += sscan.dbd
kashiyama_DBD += calc.dbd

# Include dbd files from all support applications:
#kashiyama_DBD += xxx.dbd

# Add all the support libraries needed by this IOC
#kashiyama_LIBS += xxx
kashiyama_LIBS += stream
kashiyama_LIBS += calc
kashiyama_LIBS += sscan
kashiyama_LIBS += seq pv
kashiyama_LIBS += asyn

# kashiyama_registerRecordDeviceDriver.cpp derives from kashiyama.dbd
kashiyama_SRCS += kashiyama_registerRecordDeviceDriver.cpp

# Build the main IOC entry point on workstation OSs.
kashiyama_SRCS_DEFAULT += kashiyamaMain.cpp
kashiyama_SRCS_vxWorks += -nil-

# Add support from base/src/vxWorks if needed
#kashiyama_OBJS_vxWorks += $(EPICS_BASE_BIN)/vxComLibrary

# Finally link to the EPICS Base libraries


kashiyama_LIBS += $(EPICS_BASE_IOC_LIBS)
#===========================

include $(TOP)/configure/RULES
#----------------------------------------
#  ADD RULES AFTER THIS LINE

