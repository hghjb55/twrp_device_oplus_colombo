#!/system/bin/sh
# 等待 hwservicemanager / servicemanager 就绪后，补上 vendor.sys.listeners.registered。
# 通用 Qualcomm 解密组件(init.recovery.qcom_decrypt.fbe.rc)靠
#   on property:vendor.sys.listeners.registered=true -> start gatekeeper-1-0-qti
# 来拉起 gatekeeper；gatekeeper 不启动 -> CE(用户凭据)密钥拿不到
# -> 解密流程永远等不到密码 -> 画面停在 TWRP 第一屏。
LOG=/tmp/colombo-crypto.log
i=0
while [ $i -lt 60 ]; do
    hws=$(getprop init.svc.hwservicemanager)
    sys=$(getprop sys.listeners.registered)
    ven=$(getprop vendor.sys.listeners.registered)
    echo "[$i] hws=$hws sys=$sys vendor=$ven" >> $LOG
    if [ "$ven" = "true" ] || [ "$ven" = "1" ]; then
        exit 0
    fi
    if [ "$hws" = "running" ] || [ "$sys" = "true" ] || [ "$sys" = "1" ]; then
        setprop vendor.sys.listeners.registered true
        echo "set vendor.sys.listeners.registered=true (hws=$hws sys=$sys)" >> $LOG
        exit 0
    fi
    sleep 1
    i=$((i+1))
done
echo "timeout waiting for listeners, forcing vendor.sys.listeners.registered" >> $LOG
setprop vendor.sys.listeners.registered true
exit 0
