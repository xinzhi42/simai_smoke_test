AS_SEND_LAT=3 /home/dell/sjw/simulator/bin/SimAI_simulator -t 16 -w /home/dell/sjw/simulator/output/smoke_test_extra_13/high_load.txt -n /home/dell/sjw/simulator/output/smoke_test_extra_13/FatTree_k16_1024g_8gps_400Gbps_H100 -c /home/dell/sjw/simulator/output/smoke_test_extra_13/SimAI.conf > /home/dell/sjw/simulator/output/smoke_test_extra_13/output.log 2>&1


 systemd-run --user --scope -p MemoryMax=20G -p CPUQuota=3200%  bash -c "AS_SEND_LAT=3 ./run.sh -d -t 1 -w ALLREDUCE -n FatTree_k16_1024g_8gps_400Gbps_H100 -tg Test_one_ring_fct"