# libphonenumber-android loads its metadata from assets by name.
-keep class io.michaelrocks.libphonenumber.android.** { *; }

# Room creates its generated database (WorkManager's WorkDatabase_Impl) by reflection through the no-argument
# constructor. Without this the shrinker keeps the class but strips the constructor, and the app crashes on launch.
-keep class * extends androidx.room.RoomDatabase { <init>(); }
