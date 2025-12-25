package com.ending0421.kmpohosmvp

interface Platform {
    val name: String
}

expect fun getPlatform(): Platform