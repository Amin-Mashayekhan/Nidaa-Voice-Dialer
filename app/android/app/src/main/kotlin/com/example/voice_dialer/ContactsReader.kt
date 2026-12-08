package com.example.voice_dialer

import android.content.ContentResolver
import android.database.ContentObserver
import android.database.Cursor
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.ContactsContract
import android.provider.ContactsContract.CommonDataKinds.Nickname
import android.provider.ContactsContract.CommonDataKinds.Phone
import android.provider.ContactsContract.CommonDataKinds.StructuredName
import android.provider.ContactsContract.Data

/**
 * Reads the address book: every contact that has a phone number, with its
 * nicknames and phonetic names. Nothing is stored; the answer goes to the
 * Dart side, which keeps it in memory only.
 *
 * Called on a background thread.
 */
class ContactsReader(private val resolver: ContentResolver) {

    private val projection = arrayOf(
        Data.LOOKUP_KEY,
        Data.DISPLAY_NAME_PRIMARY,
        Data.STARRED,
        Data.MIMETYPE,
        Data.DATA1,
        Data.DATA2,
        Data.DATA3,
        Data.IS_PRIMARY,
        Data.IS_SUPER_PRIMARY,
        StructuredName.PHONETIC_GIVEN_NAME,
        StructuredName.PHONETIC_MIDDLE_NAME,
        StructuredName.PHONETIC_FAMILY_NAME,
    )

    private val kinds = arrayOf(
        Phone.CONTENT_ITEM_TYPE,
        Nickname.CONTENT_ITEM_TYPE,
        StructuredName.CONTENT_ITEM_TYPE,
    )
    private val kindSelection = "${Data.MIMETYPE} IN (?, ?, ?)"

    /** Every contact with a number, as maps for the channel. */
    fun loadAll(): List<Map<String, Any?>> {
        val byKey = LinkedHashMap<String, Builder>()
        resolver.query(Data.CONTENT_URI, projection, kindSelection, kinds, null)?.use { c ->
            while (c.moveToNext()) {
                val key = c.getString(0) ?: continue
                byKey.getOrPut(key) { Builder(key) }.add(c)
            }
        }
        return byKey.values.mapNotNull { it.build() }
    }

    /** The contact as it is now, or null when it is gone or has no number. */
    fun lookup(key: String): Map<String, Any?>? {
        val uri = ContactsContract.Contacts.CONTENT_LOOKUP_URI.buildUpon().appendPath(key).build()
        val contactUri: Uri = ContactsContract.Contacts.lookupContact(resolver, uri) ?: return null
        val id = contactUri.lastPathSegment ?: return null
        val builder = Builder(key)
        resolver.query(
            Data.CONTENT_URI,
            projection,
            "${Data.CONTACT_ID} = ? AND $kindSelection",
            arrayOf(id, *kinds),
            null,
        )?.use { c ->
            while (c.moveToNext()) builder.add(c)
        }
        return builder.build()
    }

    /** Collects one contact's rows. */
    private class Builder(val key: String) {
        var name: String? = null
        var starred = false
        val altNames = LinkedHashSet<String>()
        val phones = ArrayList<Map<String, Any?>>()
        val seenNumbers = HashSet<String>()

        fun add(c: Cursor) {
            if (name == null) name = c.getString(1)
            if (c.getInt(2) != 0) starred = true
            when (c.getString(3)) {
                Phone.CONTENT_ITEM_TYPE -> addPhone(c)
                Nickname.CONTENT_ITEM_TYPE ->
                    c.getString(4)?.takeIf { it.isNotBlank() }?.let { altNames += it.trim() }
                StructuredName.CONTENT_ITEM_TYPE -> {
                    val phonetic = listOf(c.getString(9), c.getString(10), c.getString(11))
                        .filter { !it.isNullOrBlank() }
                        .joinToString(" ")
                    if (phonetic.isNotBlank()) altNames += phonetic
                }
            }
        }

        private fun addPhone(c: Cursor) {
            val number = c.getString(4)?.trim().orEmpty()
            if (number.isEmpty()) return
            // The same number saved twice (two accounts) shows once.
            if (!seenNumbers.add(number.filter { it.isDigit() || it == '+' })) return
            phones += mapOf(
                "number" to number,
                "label" to labelOf(if (c.isNull(5)) Phone.TYPE_OTHER else c.getInt(5)),
                "customLabel" to c.getString(6),
                "primary" to (c.getInt(8) != 0 || c.getInt(7) != 0),
            )
        }

        fun build(): Map<String, Any?>? {
            val shown = name?.trim().orEmpty()
            if (phones.isEmpty() || shown.isEmpty()) return null
            return mapOf(
                "key" to key,
                "name" to shown,
                "altNames" to altNames.toList(),
                "starred" to starred,
                "phones" to phones,
            )
        }

        private fun labelOf(type: Int): String = when (type) {
            Phone.TYPE_MOBILE -> "mobile"
            Phone.TYPE_HOME -> "home"
            Phone.TYPE_WORK, Phone.TYPE_WORK_MOBILE -> "work"
            Phone.TYPE_CUSTOM -> "custom"
            else -> "other"
        }
    }
}

/**
 * Tells [onChange] when the address book changes, while started. Started
 * only while the Dart side listens.
 */
class ContactsWatcher(private val resolver: ContentResolver, private val onChange: () -> Unit) {
    private val observer = object : ContentObserver(Handler(Looper.getMainLooper())) {
        override fun onChange(selfChange: Boolean) = onChange()
    }
    private var registered = false

    fun start() {
        if (registered) return
        try {
            resolver.registerContentObserver(ContactsContract.Contacts.CONTENT_URI, true, observer)
            registered = true
        } catch (_: SecurityException) {
            // No permission: nothing to watch.
        }
    }

    fun stop() {
        if (!registered) return
        resolver.unregisterContentObserver(observer)
        registered = false
    }
}
