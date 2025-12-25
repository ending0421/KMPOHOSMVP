package com.ending0421.kmpohosmvp

import kotlinx.cinterop.*
import platform.posix.*

class OhosPlatform : Platform {
    override val name: String = "HarmonyOS (ARM64)"
}

actual fun getPlatform(): Platform = OhosPlatform()
