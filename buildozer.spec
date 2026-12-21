[app]
title = MyTestApp
package.name = mytestapp
package.domain = org.test

source.dir = .
source.include_exts = py,png,jpg,kv,atlas

version = 0.1

requirements = python3,kivy

orientation = portrait
fullscreen = 0

android.api = 33
android.minapi = 21
android.ndk = 25b
android.sdk_path = /usr/local/lib/android/sdk
android.build_tools_version = 35.0.0
android.skip_update = True
android.accept_sdk_license = True
android.use_aapt2 = True