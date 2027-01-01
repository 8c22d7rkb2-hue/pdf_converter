# PdfBox-Android & FontBox R8 preservation
-keep class com.tom_roush.pdfbox.** { *; }
-keep class com.tom_roush.fontbox.** { *; }
-keep class com.tom_roush.harmony.** { *; }
-dontwarn com.tom_roush.pdfbox.**
-dontwarn org.bouncycastle.**
-keep class org.bouncycastle.** { *; }

# Google Mobile Ads & UMP R8 preservation
-keep class com.google.android.gms.ads.** { *; }
-keep class com.google.android.ump.** { *; }

# ML Kit Document Scanner R8 preservation
-keep class com.google.mlkit.** { *; }
-dontwarn com.google.mlkit.**
