# Copyright (C) 2020 SebaUbuntu's TWRP device tree generator
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or
# implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

LOCAL_PATH := device/oplus/colombo

# API
# 必须与「你要解密的那个系统」的 Android 大版本严格一致：
#   ColorOS 13 = API 33, ColorOS 14 = API 34
# recovery 的 ro.build.version.sdk / release 会参与 KeyMint 对 metadata key blob 的版本校验，
# 低于 blob 创建时的系统版本会被直接拒绝（-62 KEY_REQUIRES_UPGRADE），解密必然失败。
#
# 注意：TWRP 12.1 源码树 + API 34 是无效组合。
# 要解 ColorOS 14 的数据，请把 recovery 源码切到 twrp-14.1 分支：
#   repo init --depth=1 -u https://github.com/minimal-manifest-twrp/platform_manifest_twrp_aosp.git -b twrp-14.1
PRODUCT_SHIPPING_API_LEVEL := 34

# Dynamic
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# Enable project quotas and casefolding for emulated storage without
# sdcardfs
$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)

# A/B
ENABLE_VIRTUAL_AB := true
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota.mk)

# A/B
AB_OTA_UPDATER := true
AB_OTA_PARTITIONS += \
    boot \
    system \
    product \
    dtbo \
    vbmeta \
    vbmeta_system \
    vendor

PRODUCT_PACKAGES += \
    otapreopt_script \
    update_engine \
    update_engine_sideload \
    update_verifier

AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_system=true \
    POSTINSTALL_PATH_system=system/bin/otapreopt_script \
    FILESYSTEM_TYPE_system=ext4 \
    POSTINSTALL_OPTIONAL_system=true

# Boot control HAL
PRODUCT_PACKAGES += \
    android.hardware.boot@1.1-impl.recovery

PRODUCT_PACKAGES += \
    qcom_decrypt \
    qcom_decrypt_fbe

# Recovery ramdisk additions (rc + crypto blobs + firmware)
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/recovery/root/init.recovery.qcom.rc:root/init.recovery.qcom.rc \
    $(LOCAL_PATH)/recovery/root/init.recovery.colombo.rc:root/init.recovery.colombo.rc \
    $(LOCAL_PATH)/recovery/root/ueventd.qcom.rc:root/ueventd.qcom.rc \
    $(call find-copy-subdir-files,*,$(LOCAL_PATH)/recovery/root/system,root/system) \
    $(call find-copy-subdir-files,*,$(LOCAL_PATH)/recovery/root/vendor,root/vendor)
