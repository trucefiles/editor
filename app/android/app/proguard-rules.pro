# flutter_local_notifications keeps scheduled alerts as JSON (Gson) and
# reads them back after a restart or an app update. Its classes keep their
# names, so an update can still read what an older version saved.
-keep class com.dexterous.flutterlocalnotifications.models.** { *; }
