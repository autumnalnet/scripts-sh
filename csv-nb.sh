#!/bin/bash

#Title - genNetboxCSV
#Description - queries the dhcp workstation list for a specified host's MAC and IP, then creates CSV Files for import to Netbox
#Author - Autumn Head
#Updated - 20260202
#Operation - run in the format of: run_genNetboxCSV (BUILDING LOCATION) (DEVICE MANUFACTURER) (DEVICE MODEL) (HOSTNAME)
 
SITE_CHECK=$1
MFG_CHECK=$2
MODEL_CHECK=$3
HOST=$4
 
 
## Pre-Setup Stage - Check Presence of DHCP files and pull data into vars

#Check that the dhcp-leases repo is cloned to the git directory in userhome and that workstations.conf is present
if [ ! -f ~/git/dhcp-leases/workstations.conf ]; then
       echo "File not found:  ~/git/dhcp-leases/workstations.conf"
         echo -e "Please ensure you have the dhcp-leases repo cloned into ~/git, or this won't work"
         exit 1
fi
 
#check that the hostname provided exists
if ! grep -qwA 2 $HOST ~/git/dhcp-leases/workstations.conf; then
       echo "Invalid hostname specified, please try again"
       exit 1
fi
 
#Search the DHCP file for the MAC and IP addresses of the host specified
MAC_ADDR=$(grep -wA 2 $HOST ~/git/dhcp-leases/workstations.conf | grep -Eo '([[:xdigit:]]{2}:){5}[[:xdigit:]]{2}')
IP_ADDR=$(grep -wA 2 $HOST ~/git/dhcp-leases/workstations.conf | grep -Eo '([0-9]{1,3}\.){3}[0-9]{1,3}')
 
#check that output directories exist in the home folder of the one executing this, create if not
[ -e ~/genNetboxCSV ] || mkdir ~/genNetboxCSV

#check to see there are CSV files in the output directory that haven't been modified in the last 24 hours, deleting them if they do.
#for the sake of not re-importing old data, and potentially writing back over entries that have been updated in Netbox, we'll remove CSVs older than one day and start again.
find ~/genNetboxCSV -name '*.csv' -mmin +1440 -delete
 
 
 
 
## Setup Stage - Parsing and Normalisation of inputs, and some input reformatting.
 
#Find and Replace to edit IP Addresses in place to methodically swap Old IP ranges for new ones
#THIS MEANS THIS SCRIPT IS ONLY FUCTIONAL FOR DEVICES IN THE 10.1.0.0/22 RANGE, MOVING TO 10.10.0.0/22
#10.1.0.x becomes 10.10.1.x
#10.1.1.x becomes 10.10.2.x
#10.1.2.x becomes 10.10.3.x
#10.1.3.x becomes 10.10.4.x
if 
      [ $(echo $IP_ADDR | cut -d "." -f 3) == 0 ]; then
      echo -e "IP Address for $HOST will be:"
      IP_ADDR_NEW=$(echo $IP_ADDR | awk -F '.' '{printf("10.10.0.%d", $4)}')
      echo $IP_ADDR_NEW
elif
        [ $(echo $IP_ADDR | cut -d "." -f 3) == 1 ]; then
        echo -e "IP Address for $HOST will be:"
        IP_ADDR_NEW=$(echo $IP_ADDR | awk -F '.' '{printf("10.10.1.%d", $4)}')
        echo $IP_ADDR_NEW
elif
        [ $(echo $IP_ADDR | cut -d "." -f 3) == 2 ]; then
        echo -e "IP Address for $HOST will be:"
        IP_ADDR_NEW=$(echo $IP_ADDR | awk -F '.' '{printf("10.10.2.%d", $4)}')
        echo $IP_ADDR_NEW
elif
        [ $(echo $IP_ADDR | cut -d "." -f 3) == 3 ]; then
        echo -e "IP Address for $HOST will be:"
        IP_ADDR_NEW=$(echo $IP_ADDR | awk -F '.' '{printf("10.10.3.%d", $4)}')
        echo $IP_ADDR_NEW
else
      echo -e "This script only supports IP Addresses in th 10.1.0.0/22 subnet - The address recieved as input was:"
      echo $IP_ADDR
      exit 1
fi

#Check that the MAC address coming in from input is formatted correctly - we need xx:xx:xx:xx:xx:xx, but may have xxxx.xxxx.xxxx
if 
      [[ $MAC_ADDR =~ ^([[:xdigit:]]{2}:){5}[[:xdigit:]]{2}$ ]]; then
      echo -e "Station MAC address is:"
      echo $MAC_ADDR
      echo -e "\n"
else
      echo -e "The script didn't recieve a MAC Address in the format xx:xx:xx:xx:xx:xx - The address received as input was:"
      echo $MAC_ADDR
      exit 1
fi

#Check the input for $1 and expands & normalises to the full string in netbox
if
        [ $SITE_CHECK = office1 ]; then
        SITE="Office 1 - 123 Here Street"
elif
        [ $SITE_CHECK = office2 ]; then
        SITE="Office 2 - 456 There Road"
else
        echo -e  "Office Location Must Be One Of The Following:"
        echo -e  "office1, office2"
        exit 1
> fi
> 
> #Check the input of $2 and expands and normalises to the full name used in netbox
> if
>       [ $MFG_CHECK = dell ]; then
>         MFG="Dell"
> elif
>         [ $MFG_CHECK = hp ]; then
>         MFG="HP"
> elif
>         [ $MFG_CHECK = lenovo ]; then
>         MFG="Lenovo"
> elif
>         [ $MFG_CHECK = supermicro ]; then
>         MFG="Supermicro"
> elif
>       [ $MFG_CHECK = asus ]; then
>       MFG="ASUS"
> elif
>       [ $MFG_CHECK = asrock ]; then
>       MFG="ASRock"
> elif
>       [ $MFG_CHECK = gigabyte ]; then
>       MFG="Gigabyte"
> else
>         echo -e  "Manufacturer Type Must Be One Of The Following: \n"
>         echo -e  "dell, hp, lenovo, supermicro, asrock, asus, gigabyte"
>         exit 1
> fi
> 
> #Check the input of $3 and expands & normalises to the full name used in netbox
> 
> if 
>       [ $MODEL_CHECK = Z840 ]; then
>       MODEL="Z840 Tower Workstation"
> elif
>       [ $MODEL_CHECK = Z6-G4 ]; then
>         MODEL="Z6-G4 Tower Workstation"
> elif
>       [ $MODEL_CHECK = P620 ]; then
>         MODEL="ThinkStation P620"
> elif
>       [ $MODEL_CHECK = P720 ]; then
>         MODEL="ThinkStation P720"
> elif
>       [ $MODEL_CHECK = SuperWS ]; then
>         MODEL="SuperWorkStation AS-3014TS-I"
> elif
>       [ $MODEL_CHECK = SuperS-H11 ]; then
>       MODEL="SuperServer H11SSL-i Workstation"
> elif
>       [ $MODEL_CHECK = 5820 ]; then
>         MODEL="Precision Tower 5820"
> elif
>       [ $MODEL_CHECK = 7810 ]; then
>         MODEL="Precision Tower 7810"
> elif
>       [ $MODEL_CHECK = epycd8-2t ]; then
>       MODEL="Epyc D8-2T Workstation"
> elif
>       [ $MODEL_CHECK = trx40-taichi ]; then
>       MODEL="TRX40 Taichi Workstation"
> elif
>       [ $MODEL_CHECK = wrx80-creator ]; then
>       MODEL="WRX80 Creator Workstation"
> elif
>       [ $MODEL_CHECK = wrx80d8 ]; then
>       MODEL="WRX80 D8 T2 Workstation"
> elif
>       [ $MODEL_CHECK = trx40d8 ]; then
>       MODEL="TRX40 D8-2N2T Workstation"
> elif
>       [ $MODEL_CHECK = esc4000 ]; then
>       MODEL="ESC4000A-E11 Rack Workstation"
> elif
>       [ $MODEL_CHECK = wrx80-sage ]; then
>       MODEL="Pro WRX80E-SAGE Workstation"
> elif
>       [ $MODEL_CHECK = trx40-pro ]; then
>       MODEL="TRX40 Pro Workstation"
> elif  
>       [ $MODEL_CHECK = mc62 ]; then
>       MODEL="MC62-G40 Workstation"
> else
>       echo -e  "Host Type Must Be One Of The Following: \n"
>       echo -e  "Z840, Z6-G4, P620, P720, SuperWS, SuperS-H11, 5820, 7810, epycd8-2t, trx40-taichi, wrx80-creator, wrx80d8, trx40d8, esc4000, wrx80-sage, trx40-pro, mc62"
>       exit 1
> fi
> 
> 
> 
> 
> ## Run Stage - Generation of CSV files
> 
> #Generation of netboxHostsGen_devices.csv
> #This CSV File is used for creation of 'Devices' in netbox.
> #This is a prerequisite for genNetboxCSV_interface.csv
> 
> #Checks if line 1 of the output file is the CSV header, recreate file with header if not
> CSV_HEADER="name,status,tenant,site,location,rack,role,manufacturer,device_type,tags,parent,serial,asset_tag,position,face,latitude,longitude,airflow,cluster,virtual_chassis,vc_position,vc_priority,description,config_template,comments"
> FILE_LINE_ONE="$(cat ~/genNetboxCSV/genNetboxCSV_devices.csv | head -n 1)"
> if
>       [[ $FILE_LINE_ONE =~ $CSV_HEADER ]]; then
>       echo "genNetboxCSV_devices.csv already exists, appending device line"
> elif
>       [[ $FILE_LINE_ONE != $CSV_HEADER ]]; then
>       echo $CSV_HEADER > ~/genNetboxCSV/genNetboxCSV_devices.csv
>       echo "created genNetboxCSV_devices.csv, appending device line"
> fi
> 
> #Prints CSV line out, filling variables
> echo $HOST,active,RSP,$SITE,,,Workstation,"$MFG","$MODEL",'"netboot,legacy"',,,,,,,,,,,,,,,'imported from CSV generated by netboxHostsGen - Additional site details to be filled in' >> ~/genNetboxCSV/genNetboxCSV_devices.csv
> 
> 
> #Generation of genNetboxCSV_interface.csv
> #This CSV File is used for creation of 'Interfaces' associated with 'Devices' in netbox.
> #This is a prerequisite for genNetboxCSV_ipaddr.csv, genNetboxCSV_macaddr.csv
> 
> #Checks if line 1 of the output file is the CSV header, recreate file with header if not
> CSV_HEADER="device,name,type"
> FILE_LINE_ONE="$(cat ~/genNetboxCSV/genNetboxCSV_interface.csv | head -n 1)"
> if
>         [[ $FILE_LINE_ONE =~ $CSV_HEADER ]]; then
>         echo "genNetboxCSV_interface.csv already exists, appending interface line"
> elif
>         [[ $FILE_LINE_ONE != $CSV_HEADER ]]; then
>         echo $CSV_HEADER > ~/genNetboxCSV/genNetboxCSV_interface.csv
>         echo "created genNetboxCSV_interface.csv, appending interface line"
> fi
> 
> #Prints CSV line out, filling variables
> echo $HOST,Primary,1000base-t >> ~/genNetboxCSV/genNetboxCSV_interface.csv
> 
> 
> #Generation of genNetboxCSV_ipaddr.csv
> #This CSV File is used for creation of 'IP Addresses' associated with 'Interfaces' in netbox.
> 
> #Checks if line 1 of the output file is the CSV header, recreate file with header if not
> CSV_HEADER="interface,device,address,status,tenant,dns_namei,is_primary"
> FILE_LINE_ONE="$(cat ~/genNetboxCSV/genNetboxCSV_ipaddr.csv | head -n 1)"
> if
>         [[ $FILE_LINE_ONE =~ $CSV_HEADER ]]; then
>         echo "genNetboxCSV_ipaddr.csv already exists, appending IP address line"
> elif
>         [[ $FILE_LINE_ONE != $CSV_HEADER ]]; then
>         echo $CSV_HEADER > ~/genNetboxCSV/genNetboxCSV_ipaddr.csv
>         echo "created genNetboxCSV_ipaddr.csv, appending IP address line"
fi

#Prints CSV line out, filling variables
echo Primary,$HOST,$IP_ADDR_NEW/22,active,RSP,$HOST.rsp.com.au,true >> ~/genNetboxCSV/genNetboxCSV_ipaddr.csv


#Generation of genNetboxCSV_macaddr.csv
#This CSV File is used for creation of 'MAC Addresses' associated with 'Interfaces' in netbox.

#Checks if line 1 of the output file is the CSV header, recreate file with header if not
CSV_HEADER="interface,device,mac_address,is_primary"
FILE_LINE_ONE="$(cat ~/genNetboxCSV/genNetboxCSV_macaddr.csv | head -n 1)"
if
        [[ $FILE_LINE_ONE =~ $CSV_HEADER ]]; then
        echo "genNetboxCSV_macaddr.csv already exists, appending MAC address line"
elif
        [[ $FILE_LINE_ONE != $CSV_HEADER ]]; then
        echo $CSV_HEADER > ~/genNetboxCSV/genNetboxCSV_macaddr.csv
        echo "created genNetboxCSV_macaddr.csv, appending MAC address line"
fi

#Prints CSV line out, filling variables
echo Primary,$HOST,$MAC_ADDR,true >> ~/genNetboxCSV/genNetboxCSV_macaddr.csv


#Finish, print some things to shell
echo -e "\n"
echo -e "CSV files created, they're available at ~/genNetboxCSV"
