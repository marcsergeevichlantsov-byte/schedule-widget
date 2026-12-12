#!/usr/bin/env bash
set -e

mkdir -p app/src/main/java/ru/raspisanie/app
mkdir -p app/src/main/assets/tessdata
mkdir -p app/src/main/res/layout app/src/main/res/values app/src/main/res/xml
mkdir -p app/src/main/res/drawable app/src/main/res/mipmap-anydpi app/src/main/res/mipmap-anydpi-v26
mkdir -p signing

cat > settings.gradle <<'EOF_SETTINGS'
pluginManagement { repositories { google(); mavenCentral(); gradlePluginPortal() } }
dependencyResolutionManagement { repositories { google(); mavenCentral() } }
rootProject.name = "Raspisanie"
include ':app'
EOF_SETTINGS

cat > build.gradle <<'EOF_ROOT'
plugins { id 'com.android.application' version '8.5.2' apply false }
EOF_ROOT

cat > gradle.properties <<'EOF_PROPS'
org.gradle.jvmargs=-Xmx4g -Dfile.encoding=UTF-8
android.useAndroidX=true
android.nonTransitiveRClass=true
EOF_PROPS

cat > app/build.gradle <<'EOF_APPGRADLE'
plugins { id 'com.android.application' }
def vc = 1
try {
  def raw = project.findProperty('ciVersionCode')
  if (raw != null) vc = Integer.parseInt(String.valueOf(raw).trim())
} catch (Exception ignored) {}
def ksFile = rootProject.file('signing/keystore.jks')
android {
  namespace 'ru.raspisanie.app'
  compileSdk 34
  defaultConfig {
    applicationId "ru.raspisanie.app"
    minSdk 24
    targetSdk 34
    versionCode vc
    versionName "1.0"
    ndk { abiFilters 'arm64-v8a', 'armeabi-v7a', 'x86_64' }
  }
  signingConfigs {
    release {
      storeFile ksFile
      storePassword 'raspisanie'
      keyAlias 'raspisanie'
      keyPassword 'raspisanie'
    }
  }
  buildTypes {
    release { minifyEnabled false; signingConfig signingConfigs.release }
  }
  compileOptions {
    sourceCompatibility JavaVersion.VERSION_17
    targetCompatibility JavaVersion.VERSION_17
    coreLibraryDesugaringEnabled true
  }
  lint { abortOnError false; checkReleaseBuilds false }
}
dependencies {
  coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.0.4'
  implementation 'cz.adaptech.tesseract4android:tesseract4android:4.7.0'
  implementation 'com.tom-roush:pdfbox-android:2.0.27.0'
}
EOF_APPGRADLE

cat > app/src/main/AndroidManifest.xml <<'EOF_MANIFEST'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
  <uses-permission android:name="android.permission.VIBRATE"/>
  <application
    android:label="@string/app_name"
    android:icon="@mipmap/ic_launcher"
    android:theme="@style/AppTheme"
    android:allowBackup="true"
    android:supportsRtl="true">
    <activity
      android:name=".MainActivity"
      android:exported="true"
      android:launchMode="singleTop"
      android:configChanges="orientation|screenSize|screenLayout|keyboardHidden|uiMode|density"
      android:windowSoftInputMode="adjustResize">
      <intent-filter>
        <action android:name="android.intent.action.MAIN"/>
        <category android:name="android.intent.category.LAUNCHER"/>
      </intent-filter>
      <intent-filter>
        <action android:name="android.intent.action.SEND"/>
        <category android:name="android.intent.category.DEFAULT"/>
        <data android:mimeType="image/*"/>
      </intent-filter>
      <intent-filter>
        <action android:name="android.intent.action.SEND"/>
        <category android:name="android.intent.category.DEFAULT"/>
        <data android:mimeType="application/pdf"/>
      </intent-filter>
      <intent-filter>
        <action android:name="android.intent.action.SEND"/>
        <category android:name="android.intent.category.DEFAULT"/>
        <data android:mimeType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"/>
      </intent-filter>
      <intent-filter>
        <action android:name="android.intent.action.SEND"/>
        <category android:name="android.intent.category.DEFAULT"/>
        <data android:mimeType="application/octet-stream"/>
      </intent-filter>
      <intent-filter>
        <action android:name="android.intent.action.SEND"/>
        <category android:name="android.intent.category.DEFAULT"/>
        <data android:mimeType="text/plain"/>
      </intent-filter>
      <intent-filter>
        <action android:name="android.intent.action.SEND"/>
        <category android:name="android.intent.category.DEFAULT"/>
        <data android:mimeType="text/csv"/>
      </intent-filter>
      <intent-filter>
        <action android:name="android.intent.action.SEND"/>
        <category android:name="android.intent.category.DEFAULT"/>
        <data android:mimeType="application/json"/>
      </intent-filter>
    </activity>
    <receiver android:name=".WidgetProvider" android:exported="true" android:label="@string/widget_label">
      <intent-filter>
        <action android:name="android.appwidget.action.APPWIDGET_UPDATE"/>
        <action android:name="android.intent.action.DATE_CHANGED"/>
        <action android:name="android.intent.action.TIME_SET"/>
        <action android:name="android.intent.action.TIMEZONE_CHANGED"/>
      </intent-filter>
      <meta-data android:name="android.appwidget.provider" android:resource="@xml/widget_info"/>
    </receiver>
    <service
      android:name=".WidgetListService"
      android:exported="true"
      android:permission="android.permission.BIND_REMOTEVIEWS"/>
  </application>
</manifest>
EOF_MANIFEST

cat > app/src/main/res/values/strings.xml <<'EOF_STRINGS'
<?xml version="1.0" encoding="utf-8"?>
<resources>
  <string name="app_name">Расписание</string>
  <string name="widget_label">Расписание уроков</string>
  <string name="widget_description">Уроки на сегодня. Растягивается за края, настраивается в приложении.</string>
</resources>
EOF_STRINGS

cat > app/src/main/res/values/colors.xml <<'EOF_COLORS'
<?xml version="1.0" encoding="utf-8"?>
<resources>
  <color name="ink">#0B0F1E</color>
  <color name="iconBg">#1B2150</color>
</resources>
EOF_COLORS

cat > app/src/main/res/values/styles.xml <<'EOF_STYLES'
<?xml version="1.0" encoding="utf-8"?>
<resources>
  <style name="AppTheme" parent="@android:style/Theme.Material.NoActionBar">
    <item name="android:statusBarColor">@color/ink</item>
    <item name="android:navigationBarColor">@color/ink</item>
    <item name="android:windowBackground">@color/ink</item>
    <item name="android:colorAccent">#22D3EE</item>
  </style>
</resources>
EOF_STYLES

cat > app/src/main/res/xml/widget_info.xml <<'EOF_WINFO'
<?xml version="1.0" encoding="utf-8"?>
<appwidget-provider xmlns:android="http://schemas.android.com/apk/res/android"
  android:minWidth="180dp"
  android:minHeight="110dp"
  android:minResizeWidth="140dp"
  android:minResizeHeight="60dp"
  android:targetCellWidth="4"
  android:targetCellHeight="2"
  android:resizeMode="horizontal|vertical"
  android:updatePeriodMillis="1800000"
  android:initialLayout="@layout/widget"
  android:previewLayout="@layout/widget_preview"
  android:previewImage="@drawable/widget_preview_img"
  android:description="@string/widget_description"
  android:widgetCategory="home_screen"/>
EOF_WINFO

cat > app/src/main/res/layout/widget.xml <<'EOF_WLAYOUT'
<?xml version="1.0" encoding="utf-8"?>
<FrameLayout xmlns:android="http://schemas.android.com/apk/res/android"
  android:id="@+id/root" android:layout_width="match_parent" android:layout_height="match_parent">
  <ImageView android:id="@+id/bg" android:layout_width="match_parent" android:layout_height="match_parent"
    android:scaleType="fitXY" android:importantForAccessibility="no"/>
  <LinearLayout android:id="@+id/listMode" android:layout_width="match_parent" android:layout_height="match_parent"
    android:orientation="vertical" android:padding="12dp">
    <LinearLayout android:id="@+id/header" android:layout_width="match_parent" android:layout_height="wrap_content"
      android:orientation="horizontal" android:gravity="center_vertical" android:paddingBottom="6dp">
      <TextView android:id="@+id/day" android:layout_width="wrap_content" android:layout_height="wrap_content"
        android:textSize="15sp" android:textStyle="bold" android:text="Понедельник" android:textColor="#F2F4FF"/>
      <TextView android:id="@+id/date" android:layout_width="wrap_content" android:layout_height="wrap_content"
        android:textSize="11sp" android:paddingStart="6dp" android:textColor="#B3F2F4FF" android:text="12 декабря"/>
      <View android:layout_width="0dp" android:layout_height="1dp" android:layout_weight="1"/>
      <TextView android:id="@+id/ovr" android:layout_width="wrap_content" android:layout_height="wrap_content"
        android:textSize="10sp" android:textStyle="bold" android:text="изменён" android:textColor="#22D3EE"
        android:visibility="gone"/>
    </LinearLayout>
    <ListView android:id="@+id/list" android:layout_width="match_parent" android:layout_height="0dp"
      android:layout_weight="1" android:divider="@null" android:dividerHeight="0dp"/>
    <TextView android:id="@+id/empty" android:layout_width="match_parent" android:layout_height="0dp"
      android:layout_weight="1" android:gravity="center" android:textSize="14sp"
      android:text="Сегодня уроков нет" android:textColor="#B3F2F4FF" android:visibility="gone"/>
    <TextView android:id="@+id/footer" android:layout_width="match_parent" android:layout_height="wrap_content"
      android:textSize="11sp" android:paddingTop="5dp" android:maxLines="1" android:ellipsize="end"
      android:textColor="#B3F2F4FF" android:text=""/>
  </LinearLayout>
  <LinearLayout android:id="@+id/nextMode" android:layout_width="match_parent" android:layout_height="match_parent"
    android:orientation="vertical" android:padding="14dp" android:gravity="center_vertical" android:visibility="gone">
    <TextView android:id="@+id/nDay" android:layout_width="match_parent" android:layout_height="wrap_content"
      android:textSize="11sp" android:textColor="#B3F2F4FF" android:text="Понедельник · 12 декабря"/>
    <TextView android:id="@+id/nName" android:layout_width="match_parent" android:layout_height="wrap_content"
      android:textSize="20sp" android:textStyle="bold" android:maxLines="2" android:ellipsize="end"
      android:paddingTop="2dp" android:textColor="#F2F4FF" android:text="Алгебра"/>
    <TextView android:id="@+id/nTime" android:layout_width="match_parent" android:layout_height="wrap_content"
      android:textSize="13sp" android:paddingTop="3dp" android:textColor="#22D3EE" android:text="08:30 – 09:15"/>
    <TextView android:id="@+id/nRoom" android:layout_width="match_parent" android:layout_height="wrap_content"
      android:textSize="12sp" android:textColor="#B3F2F4FF" android:text="каб. 214"/>
    <TextView android:id="@+id/nNext" android:layout_width="match_parent" android:layout_height="wrap_content"
      android:textSize="11sp" android:paddingTop="4dp" android:maxLines="1" android:ellipsize="end"
      android:textColor="#80F2F4FF" android:text=""/>
  </LinearLayout>
</FrameLayout>
EOF_WLAYOUT

cat > app/src/main/res/layout/widget_row.xml <<'EOF_WROW'
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
  android:id="@+id/rowRoot" android:layout_width="match_parent" android:layout_height="wrap_content"
  android:orientation="horizontal" android:gravity="center_vertical"
  android:paddingStart="6dp" android:paddingEnd="6dp" android:paddingTop="6dp" android:paddingBottom="6dp">
  <TextView android:id="@+id/num" android:layout_width="20dp" android:layout_height="wrap_content"
    android:textSize="12sp" android:gravity="center" android:textColor="#80F2F4FF" android:text="1"/>
  <View android:id="@+id/bar" android:layout_width="3dp" android:layout_height="30dp"
    android:layout_marginStart="5dp" android:background="#7C6CFF"/>
  <LinearLayout android:layout_width="0dp" android:layout_height="wrap_content" android:layout_weight="1"
    android:orientation="vertical" android:paddingStart="9dp">
    <TextView android:id="@+id/name" android:layout_width="match_parent" android:layout_height="wrap_content"
      android:textSize="14sp" android:textStyle="bold" android:maxLines="1" android:ellipsize="end"
      android:textColor="#F2F4FF" android:text="Алгебра"/>
    <TextView android:id="@+id/sub" android:layout_width="match_parent" android:layout_height="wrap_content"
      android:textSize="11sp" android:maxLines="1" android:ellipsize="end"
      android:textColor="#B3F2F4FF" android:text="08:30 – 09:15 · каб. 214"/>
  </LinearLayout>
  <TextView android:id="@+id/now" android:layout_width="wrap_content" android:layout_height="wrap_content"
    android:textSize="9sp" android:textStyle="bold" android:text="СЕЙЧАС" android:textColor="#22D3EE"
    android:paddingStart="6dp" android:visibility="gone"/>
</LinearLayout>
EOF_WROW

cat > app/src/main/res/layout/widget_preview.xml <<'EOF_WPREV'
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
  android:layout_width="match_parent" android:layout_height="match_parent"
  android:orientation="vertical" android:padding="14dp" android:background="@drawable/widget_preview_bg">
  <TextView android:layout_width="match_parent" android:layout_height="wrap_content"
    android:text="Понедельник · 12 декабря" android:textSize="12sp" android:textColor="#B3F2F4FF"/>
  <TextView android:layout_width="match_parent" android:layout_height="wrap_content" android:paddingTop="8dp"
    android:text="1 · Алгебра — 08:30 · каб. 214" android:textSize="14sp" android:textStyle="bold" android:textColor="#F2F4FF"/>
  <TextView android:layout_width="match_parent" android:layout_height="wrap_content" android:paddingTop="6dp"
    android:text="2 · Русский язык — 09:25 · каб. 305" android:textSize="14sp" android:textStyle="bold" android:textColor="#F2F4FF"/>
  <TextView android:layout_width="match_parent" android:layout_height="wrap_content" android:paddingTop="6dp"
    android:text="3 · Английский — 10:25 · каб. 118" android:textSize="14sp" android:textStyle="bold" android:textColor="#F2F4FF"/>
  <TextView android:layout_width="match_parent" android:layout_height="wrap_content" android:paddingTop="8dp"
    android:text="Далее: 09:25 · Русский язык" android:textSize="11sp" android:textColor="#22D3EE"/>
</LinearLayout>
EOF_WPREV

cat > app/src/main/res/drawable/widget_preview_bg.xml <<'EOF_PBGR'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
  <corners android:radius="22dp"/>
  <gradient android:angle="315" android:startColor="#171C4A" android:endColor="#3B1D6E"/>
</shape>
EOF_PBGR

cat > app/src/main/res/drawable/widget_preview_img.xml <<'EOF_PIMG'
<?xml version="1.0" encoding="utf-8"?>
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
  <item>
    <shape android:shape="rectangle">
      <corners android:radius="22dp"/>
      <gradient android:angle="315" android:startColor="#171C4A" android:endColor="#3B1D6E"/>
    </shape>
  </item>
  <item android:gravity="top|left" android:left="16dp" android:top="18dp" android:width="90dp" android:height="9dp">
    <shape android:shape="rectangle"><corners android:radius="5dp"/><solid android:color="#59FFFFFF"/></shape>
  </item>
  <item android:gravity="top|left" android:left="16dp" android:top="40dp" android:width="130dp" android:height="11dp">
    <shape android:shape="rectangle"><corners android:radius="5dp"/><solid android:color="#40FFFFFF"/></shape>
  </item>
  <item android:gravity="top|left" android:left="16dp" android:top="60dp" android:width="110dp" android:height="11dp">
    <shape android:shape="rectangle"><corners android:radius="5dp"/><solid android:color="#40FFFFFF"/></shape>
  </item>
  <item android:gravity="top|left" android:left="16dp" android:top="80dp" android:width="70dp" android:height="9dp">
    <shape android:shape="rectangle"><corners android:radius="5dp"/><solid android:color="#6622D3EE"/></shape>
  </item>
</layer-list>
EOF_PIMG

cat > app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml <<'EOF_ICON26'
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
  <background android:drawable="@color/iconBg"/>
  <foreground android:drawable="@drawable/ic_launcher_fg"/>
</adaptive-icon>
EOF_ICON26

cat > app/src/main/res/drawable/ic_launcher_fg.xml <<'EOF_ICONFG'
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
  xmlns:aapt="http://schemas.android.com/aapt"
  android:width="108dp" android:height="108dp" android:viewportWidth="108" android:viewportHeight="108">
  <path android:pathData="M36,30 H72 A8,8 0 0 1 80,38 V76 A8,8 0 0 1 72,84 H36 A8,8 0 0 1 28,76 V38 A8,8 0 0 1 36,30 Z">
    <aapt:attr name="android:fillColor">
      <gradient android:startX="28" android:startY="30" android:endX="80" android:endY="84" android:type="linear">
        <item android:offset="0" android:color="#7C6CFF"/>
        <item android:offset="1" android:color="#22D3EE"/>
      </gradient>
    </aapt:attr>
  </path>
  <path android:pathData="M39,24 h5 v12 h-5 z M64,24 h5 v12 h-5 z" android:fillColor="#F2F4FF"/>
  <path android:pathData="M37,50 H71" android:strokeColor="#D9FFFFFF" android:strokeWidth="4" android:strokeLineCap="round"/>
  <path android:pathData="M37,60 H60" android:strokeColor="#B3FFFFFF" android:strokeWidth="4" android:strokeLineCap="round"/>
  <path android:pathData="M37,70 H56" android:strokeColor="#B3FFFFFF" android:strokeWidth="4" android:strokeLineCap="round"/>
  <path android:pathData="M66,66 a4.5,4.5 0 1 0 0.001,0 z" android:fillColor="#FFB020"/>
</vector>
EOF_ICONFG

cat > app/src/main/res/mipmap-anydpi/ic_launcher.xml <<'EOF_ICON'
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
  xmlns:aapt="http://schemas.android.com/aapt"
  android:width="48dp" android:height="48dp" android:viewportWidth="108" android:viewportHeight="108">
  <path android:pathData="M20,8 H88 A12,12 0 0 1 100,20 V88 A12,12 0 0 1 88,100 H20 A12,12 0 0 1 8,88 V20 A12,12 0 0 1 20,8 Z"
    android:fillColor="#1B2150"/>
  <path android:pathData="M36,30 H72 A8,8 0 0 1 80,38 V76 A8,8 0 0 1 72,84 H36 A8,8 0 0 1 28,76 V38 A8,8 0 0 1 36,30 Z">
    <aapt:attr name="android:fillColor">
      <gradient android:startX="28" android:startY="30" android:endX="80" android:endY="84" android:type="linear">
        <item android:offset="0" android:color="#7C6CFF"/>
        <item android:offset="1" android:color="#22D3EE"/>
      </gradient>
    </aapt:attr>
  </path>
  <path android:pathData="M39,24 h5 v12 h-5 z M64,24 h5 v12 h-5 z" android:fillColor="#F2F4FF"/>
  <path android:pathData="M37,50 H71" android:strokeColor="#D9FFFFFF" android:strokeWidth="4" android:strokeLineCap="round"/>
  <path android:pathData="M37,60 H60" android:strokeColor="#B3FFFFFF" android:strokeWidth="4" android:strokeLineCap="round"/>
  <path android:pathData="M37,70 H56" android:strokeColor="#B3FFFFFF" android:strokeWidth="4" android:strokeLineCap="round"/>
  <path android:pathData="M66,66 a4.5,4.5 0 1 0 0.001,0 z" android:fillColor="#FFB020"/>
</vector>
EOF_ICON

cat > app/src/main/java/ru/raspisanie/app/Store.java <<'EOF_STORE'
package ru.raspisanie.app;

import android.content.Context;
import android.content.SharedPreferences;
import org.json.JSONArray;
import org.json.JSONObject;
import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.text.SimpleDateFormat;
import java.time.LocalDate;
import java.util.Date;
import java.util.Locale;

public class Store {
  static final String PREFS = "raspisanie";
  static final String KEY = "data";
  static final String[] DAYS = {"", "Понедельник", "Вторник", "Среда", "Четверг", "Пятница", "Суббота", "Воскресенье"};
  static final String[] PALETTE = {"#7C6CFF", "#FF6B6B", "#35C7F0", "#34F5C5", "#9BE15D", "#FFB020", "#FF4D8D", "#E8FF5C"};
  static final String[][] SUBJECTS = {
    {"алгебр|геомет|матем", "#7C6CFF"}, {"русск|литер", "#FF6B6B"}, {"физик", "#35C7F0"},
    {"хими", "#34F5C5"}, {"биол", "#9BE15D"}, {"истор|общест", "#FFB020"},
    {"англ|нем|франц|яз", "#FF4D8D"}, {"информ", "#E8FF5C"}, {"физк", "#FF8A3D"},
    {"географ", "#4DA6FF"}, {"обж|обзр", "#FF5470"}, {"музык|изо|технолог", "#C084FC"}
  };

  public static synchronized String load(Context c) {
    SharedPreferences p = c.getSharedPreferences(PREFS, Context.MODE_PRIVATE);
    String s = p.getString(KEY, null);
    if (s != null) return s;
    try {
      BufferedReader r = new BufferedReader(new InputStreamReader(c.getAssets().open("seed.json"), "UTF-8"));
      StringBuilder b = new StringBuilder(); String line;
      while ((line = r.readLine()) != null) b.append(line).append('\n');
      r.close();
      s = b.toString();
      new JSONObject(s);
    } catch (Exception e) {
      s = "{\"version\":1,\"schedule\":{},\"bells\":[],\"overrides\":{},\"settings\":{},\"meta\":{}}";
    }
    p.edit().putString(KEY, s).apply();
    return s;
  }

  public static synchronized boolean save(Context c, String json) {
    try { new JSONObject(json); } catch (Exception e) { return false; }
    c.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putString(KEY, json).commit();
    WidgetProvider.refreshAll(c);
    return true;
  }

  public static JSONObject data(Context c) {
    try { return new JSONObject(load(c)); } catch (Exception e) { return new JSONObject(); }
  }

  public static JSONObject settings(Context c) {
    JSONObject s = data(c).optJSONObject("settings");
    return s != null ? s : new JSONObject();
  }

  public static int color(JSONObject s, String k, String def) {
    try { return android.graphics.Color.parseColor(s.optString(k, def)); }
    catch (Exception e) { return android.graphics.Color.parseColor(def); }
  }

  public static int alpha(int color, float a) {
    int al = Math.round(android.graphics.Color.alpha(color) * a);
    return (color & 0x00FFFFFF) | (al << 24);
  }

  public static int hm(String t) {
    try {
      String[] p = t.trim().split(":");
      return Integer.parseInt(p[0]) * 60 + Integer.parseInt(p[1]);
    } catch (Exception e) { return -1; }
  }

  public static int nowMin() {
    java.util.Calendar cal = java.util.Calendar.getInstance();
    return cal.get(java.util.Calendar.HOUR_OF_DAY) * 60 + cal.get(java.util.Calendar.MINUTE);
  }

  public static String lessonColor(String name) {
    String n = name == null ? "" : name.toLowerCase(Locale.ROOT);
    for (String[] m : SUBJECTS) if (n.matches(".*(" + m[0] + ").*")) return m[1];
    int h = 0;
    for (int i = 0; i < n.length(); i++) h = h * 31 + n.charAt(i);
    return PALETTE[Math.abs(h) % PALETTE.length];
  }

  public static class Today {
    public JSONArray lessons = new JSONArray();
    public boolean override;
    public String dayName = "";
    public String dateLabel = "";
    public int cur = -1, next = -1;
  }

  public static Today today(Context c) {
    Today t = new Today();
    LocalDate d = LocalDate.now();
    int iso = d.getDayOfWeek().getValue();
    t.dayName = DAYS[iso];
    t.dateLabel = new SimpleDateFormat("d MMMM", new Locale("ru")).format(new Date());
    JSONObject data = data(c);
    JSONArray arr = null;
    JSONObject ov = data.optJSONObject("overrides");
    if (ov != null) arr = ov.optJSONArray(d.toString());
    if (arr != null) t.override = true;
    else {
      JSONObject sch = data.optJSONObject("schedule");
      if (sch != null) arr = sch.optJSONArray(String.valueOf(iso));
    }
    JSONArray bells = data.optJSONArray("bells");
    int now = nowMin();
    if (arr != null) {
      for (int i = 0; i < arr.length(); i++) {
        JSONObject l = arr.optJSONObject(i);
        if (l == null) continue;
        JSONObject r = new JSONObject();
        String st = l.optString("start", ""), en = l.optString("end", "");
        JSONObject bell = bells != null ? bells.optJSONObject(i) : null;
        if (st.isEmpty() && bell != null) st = bell.optString("start", "");
        if (en.isEmpty() && bell != null) en = bell.optString("end", "");
        try {
          r.put("name", l.optString("name", "Урок"));
          r.put("room", l.optString("room", ""));
          r.put("start", st); r.put("end", en);
        } catch (Exception ignored) {}
        t.lessons.put(r);
        int s = hm(st), e = hm(en);
        if (s >= 0 && e >= 0 && now >= s && now < e && t.cur < 0) t.cur = i;
        if (s >= 0 && s > now && t.next < 0) t.next = i;
      }
    }
    return t;
  }

  public static String sub(JSONObject l, boolean times, boolean rooms) {
    StringBuilder b = new StringBuilder();
    String st = l.optString("start", ""), en = l.optString("end", ""), room = l.optString("room", "");
    if (times && !st.isEmpty()) {
      b.append(st);
      if (!en.isEmpty()) b.append(" – ").append(en);
    }
    if (rooms && !room.isEmpty()) {
      if (b.length() > 0) b.append(" · ");
      b.append(room.matches("\\d.*") ? "каб. " + room : room);
    }
    return b.toString();
  }
}
EOF_STORE

cat > app/src/main/java/ru/raspisanie/app/Ui.java <<'EOF_UI'
package ru.raspisanie.app;

import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.LinearGradient;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.RectF;
import android.graphics.Shader;
import org.json.JSONObject;

public class Ui {
  public static int dp(Context c, float v) {
    return Math.round(v * c.getResources().getDisplayMetrics().density);
  }

  public static Bitmap background(Context c, int wPx, int hPx, JSONObject s) {
    int w = Math.max(64, Math.min(1024, wPx));
    int h = Math.max(64, Math.min(1024, hPx));
    Bitmap b = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888);
    Canvas cv = new Canvas(b);
    float a = (float) s.optDouble("alpha", 0.94);
    int c1 = Store.alpha(Store.color(s, "bg1", "#171C4A"), a);
    int c2 = Store.alpha(Store.color(s, "bg2", "#3B1D6E"), a);
    double ang = Math.toRadians(s.optDouble("angle", 135));
    float cx = w / 2f, cy = h / 2f;
    double diag = Math.sqrt(w * w + h * h) / 2.0;
    float dx = (float) (Math.sin(ang) * diag), dy = (float) (-Math.cos(ang) * diag);
    float radius = Math.min(dp(c, (float) s.optDouble("radius", 22)), Math.min(w, h) / 2f);
    Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
    p.setShader(new LinearGradient(cx - dx, cy - dy, cx + dx, cy + dy, c1, c2, Shader.TileMode.CLAMP));
    RectF r = new RectF(0, 0, w, h);
    Path path = new Path();
    path.addRoundRect(r, radius, radius, Path.Direction.CW);
    cv.drawPath(path, p);
    if (s.optBoolean("border", false)) {
      Paint st = new Paint(Paint.ANTI_ALIAS_FLAG);
      st.setStyle(Paint.Style.STROKE);
      st.setStrokeWidth(dp(c, 1.5f));
      st.setColor(Store.alpha(Store.color(s, "accent", "#22D3EE"), 0.55f));
      float inset = dp(c, 1f);
      RectF ri = new RectF(inset, inset, w - inset, h - inset);
      cv.drawRoundRect(ri, Math.max(2, radius - inset), Math.max(2, radius - inset), st);
    }
    Paint glint = new Paint(Paint.ANTI_ALIAS_FLAG);
    glint.setShader(new LinearGradient(0, 0, 0, h * 0.35f,
      Store.alpha(Color.WHITE, 0.10f * a), Color.TRANSPARENT, Shader.TileMode.CLAMP));
    cv.drawPath(path, glint);
    return b;
  }
}
EOF_UI

cat > app/src/main/java/ru/raspisanie/app/WidgetProvider.java <<'EOF_PROVIDER'
package ru.raspisanie.app;

import android.app.PendingIntent;
import android.appwidget.AppWidgetManager;
import android.appwidget.AppWidgetProvider;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.view.View;
import android.widget.RemoteViews;
import org.json.JSONObject;

public class WidgetProvider extends AppWidgetProvider {
  static final String EXTRA_ID = "wid";

  @Override public void onUpdate(Context c, AppWidgetManager m, int[] ids) {
    for (int id : ids) updateOne(c, m, id);
  }

  @Override public void onAppWidgetOptionsChanged(Context c, AppWidgetManager m, int id, Bundle opts) {
    updateOne(c, m, id);
  }

  @Override public void onReceive(Context c, Intent i) {
    super.onReceive(c, i);
    String a = i.getAction();
    if (Intent.ACTION_DATE_CHANGED.equals(a) || Intent.ACTION_TIME_CHANGED.equals(a)
        || Intent.ACTION_TIMEZONE_CHANGED.equals(a)) refreshAll(c);
  }

  public static void refreshAll(Context c) {
    AppWidgetManager m = AppWidgetManager.getInstance(c);
    int[] ids = m.getAppWidgetIds(new ComponentName(c, WidgetProvider.class));
    for (int id : ids) updateOne(c, m, id);
  }

  static void updateOne(Context c, AppWidgetManager m, int id) {
    JSONObject s = Store.settings(c);
    Store.Today t = Store.today(c);
    Bundle opts = m.getAppWidgetOptions(id);
    int minH = opts.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, 110);
    int maxW = opts.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH,
      opts.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 250));
    int maxH = opts.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, Math.max(minH, 180));
    String mode = s.optString("mode", "auto");
    boolean next = mode.equals("next") || (mode.equals("auto") && minH < 128);
    float font = (float) s.optDouble("font", 1.0);
    int text = Store.color(s, "text", "#F2F4FF");
    int accent = Store.color(s, "accent", "#22D3EE");
    int sub = Store.alpha(text, 0.72f), faint = Store.alpha(text, 0.5f);

    RemoteViews rv = new RemoteViews(c.getPackageName(), R.layout.widget);
    rv.setImageViewBitmap(R.id.bg, Ui.background(c, Ui.dp(c, maxW), Ui.dp(c, Math.max(minH, maxH)), s));

    Intent open = new Intent(c, MainActivity.class);
    PendingIntent pi = PendingIntent.getActivity(c, 0, open,
      PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT);
    rv.setOnClickPendingIntent(R.id.root, pi);

    rv.setViewVisibility(R.id.listMode, next ? View.GONE : View.VISIBLE);
    rv.setViewVisibility(R.id.nextMode, next ? View.VISIBLE : View.GONE);

    if (!next) {
      boolean header = s.optBoolean("header", true);
      rv.setViewVisibility(R.id.header, header ? View.VISIBLE : View.GONE);
      rv.setTextViewText(R.id.day, t.dayName);
      rv.setTextViewText(R.id.date, t.dateLabel);
      rv.setTextColor(R.id.day, text);
      rv.setTextColor(R.id.date, sub);
      rv.setTextViewTextSize(R.id.day, android.util.TypedValue.COMPLEX_UNIT_SP, 15 * font);
      rv.setTextViewTextSize(R.id.date, android.util.TypedValue.COMPLEX_UNIT_SP, 11 * font);
      rv.setViewVisibility(R.id.ovr, t.override ? View.VISIBLE : View.GONE);
      rv.setTextColor(R.id.ovr, accent);

      Intent svc = new Intent(c, WidgetListService.class);
      svc.putExtra(EXTRA_ID, id);
      svc.setData(Uri.parse("raspisanie://widget/" + id));
      rv.setRemoteAdapter(R.id.list, svc);
      rv.setEmptyView(R.id.list, R.id.empty);
      rv.setTextViewText(R.id.empty, t.lessons.length() == 0 ? "Сегодня уроков нет ✨" : "");
      rv.setTextColor(R.id.empty, sub);
      rv.setPendingIntentTemplate(R.id.list, pi);

      String footer;
      if (t.cur >= 0) {
        JSONObject l = t.lessons.optJSONObject(t.cur);
        footer = "Идёт: " + l.optString("name") + (l.optString("end").isEmpty() ? "" : " · до " + l.optString("end"));
      } else if (t.next >= 0) {
        JSONObject l = t.lessons.optJSONObject(t.next);
        footer = "Далее: " + (l.optString("start").isEmpty() ? "" : l.optString("start") + " · ") + l.optString("name");
      } else footer = t.lessons.length() == 0 ? "Свободный день" : "Уроки закончены ✓";
      rv.setTextViewText(R.id.footer, footer);
      rv.setTextColor(R.id.footer, t.cur >= 0 ? accent : sub);
      rv.setTextViewTextSize(R.id.footer, android.util.TypedValue.COMPLEX_UNIT_SP, 11 * font);
    } else {
      rv.setTextViewText(R.id.nDay, t.dayName + " · " + t.dateLabel + (t.override ? " · изменён" : ""));
      rv.setTextColor(R.id.nDay, sub);
      String name, time, room = "", after = "";
      if (t.cur >= 0) {
        JSONObject l = t.lessons.optJSONObject(t.cur);
        name = l.optString("name");
        int e = Store.hm(l.optString("end"));
        time = "Идёт сейчас" + (e >= 0 ? " · осталось " + Math.max(0, e - Store.nowMin()) + " мин" : "");
        room = Store.sub(l, false, true);
        if (t.next >= 0) {
          JSONObject n = t.lessons.optJSONObject(t.next);
          after = "Потом: " + (n.optString("start").isEmpty() ? "" : n.optString("start") + " · ") + n.optString("name");
        }
      } else if (t.next >= 0) {
        JSONObject l = t.lessons.optJSONObject(t.next);
        name = l.optString("name");
        int st = Store.hm(l.optString("start"));
        time = (l.optString("start").isEmpty() ? "Скоро" : "В " + l.optString("start"))
          + (st >= 0 ? " · через " + (st - Store.nowMin()) + " мин" : "");
        room = Store.sub(l, false, true);
      } else {
        name = t.lessons.length() == 0 ? "Уроков нет ✨" : "Уроки закончены";
        time = t.lessons.length() == 0 ? "Свободный день" : "Можно отдыхать ✓";
      }
      rv.setTextViewText(R.id.nName, name);
      rv.setTextViewText(R.id.nTime, time);
      rv.setTextViewText(R.id.nRoom, room);
      rv.setTextViewText(R.id.nNext, after);
      rv.setTextColor(R.id.nName, text);
      rv.setTextColor(R.id.nTime, accent);
      rv.setTextColor(R.id.nRoom, sub);
      rv.setTextColor(R.id.nNext, faint);
      rv.setTextViewTextSize(R.id.nName, android.util.TypedValue.COMPLEX_UNIT_SP, 20 * font);
      rv.setTextViewTextSize(R.id.nTime, android.util.TypedValue.COMPLEX_UNIT_SP, 13 * font);
      rv.setViewVisibility(R.id.nRoom, room.isEmpty() ? View.GONE : View.VISIBLE);
      rv.setViewVisibility(R.id.nNext, after.isEmpty() ? View.GONE : View.VISIBLE);
    }
    m.updateAppWidget(id, rv);
    m.notifyAppWidgetViewDataChanged(id, R.id.list);
  }
}
EOF_PROVIDER

cat > app/src/main/java/ru/raspisanie/app/WidgetListService.java <<'EOF_WSERVICE'
package ru.raspisanie.app;

import android.appwidget.AppWidgetManager;
import android.content.Context;
import android.content.Intent;
import android.util.TypedValue;
import android.view.View;
import android.widget.RemoteViews;
import android.widget.RemoteViewsService;
import org.json.JSONObject;

public class WidgetListService extends RemoteViewsService {
  @Override public RemoteViewsFactory onGetViewFactory(Intent intent) {
    return new Factory(getApplicationContext(), intent.getIntExtra(WidgetProvider.EXTRA_ID, 0));
  }

  static class Factory implements RemoteViewsFactory {
    final Context c; final int id;
    Store.Today t; JSONObject s; int maxRows = 6;

    Factory(Context c, int id) { this.c = c; this.id = id; }

    @Override public void onCreate() {}

    @Override public void onDataSetChanged() {
      t = Store.today(c);
      s = Store.settings(c);
      int h = AppWidgetManager.getInstance(c).getAppWidgetOptions(id)
        .getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, 110);
      int used = 24 + 22 + (s.optBoolean("header", true) ? 40 : 0);
      maxRows = Math.max(1, Math.min(10, (h - used) / 46));
    }

    @Override public void onDestroy() {}
    @Override public int getCount() { return t == null ? 0 : Math.min(t.lessons.length(), maxRows); }
    @Override public long getItemId(int p) { return p; }
    @Override public boolean hasStableIds() { return true; }
    @Override public RemoteViews getLoadingView() { return null; }
    @Override public int getViewTypeCount() { return 1; }

    @Override public RemoteViews getViewAt(int p) {
      RemoteViews rv = new RemoteViews(c.getPackageName(), R.layout.widget_row);
      JSONObject l = t.lessons.optJSONObject(p);
      if (l == null) return rv;
      float font = (float) s.optDouble("font", 1.0);
      int text = Store.color(s, "text", "#F2F4FF");
      int accent = Store.color(s, "accent", "#22D3EE");
      boolean current = s.optBoolean("glow", true) && p == t.cur;
      boolean past = s.optBoolean("dim", true) && t.cur >= 0 && p < t.cur;
      if (!past && t.cur < 0 && t.next >= 0 && p < t.next && s.optBoolean("dim", true)) past = true;
      rv.setTextViewText(R.id.num, String.valueOf(p + 1));
      rv.setTextViewText(R.id.name, l.optString("name"));
      String sub = Store.sub(l, s.optBoolean("times", true), s.optBoolean("rooms", true));
      rv.setTextViewText(R.id.sub, sub);
      rv.setViewVisibility(R.id.sub, sub.isEmpty() ? View.GONE : View.VISIBLE);
      rv.setTextColor(R.id.num, Store.alpha(text, 0.5f));
      rv.setTextColor(R.id.name, text);
      rv.setTextColor(R.id.sub, Store.alpha(text, 0.72f));
      rv.setTextColor(R.id.now, accent);
      rv.setTextViewTextSize(R.id.name, TypedValue.COMPLEX_UNIT_SP, 14 * font);
      rv.setTextViewTextSize(R.id.sub, TypedValue.COMPLEX_UNIT_SP, 11 * font);
      rv.setInt(R.id.bar, "setBackgroundColor",
        android.graphics.Color.parseColor(Store.lessonColor(l.optString("name"))));
      rv.setInt(R.id.rowRoot, "setBackgroundColor", current ? Store.alpha(accent, 0.16f) : 0);
      rv.setViewVisibility(R.id.now, current ? View.VISIBLE : View.GONE);
      rv.setFloat(R.id.rowRoot, "setAlpha", past ? 0.45f : 1f);
      rv.setOnClickFillInIntent(R.id.rowRoot, new Intent());
      return rv;
    }
  }
}
EOF_WSERVICE

cat > app/src/main/java/ru/raspisanie/app/Tess.java <<'EOF_TESS'
package ru.raspisanie.app;

import android.content.Context;
import android.graphics.Bitmap;
import com.googlecode.tesseract.android.TessBaseAPI;
import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.io.OutputStream;

public class Tess {
  static TessBaseAPI api;

  static synchronized boolean ensure(Context c) {
    if (api != null) return true;
    try {
      File dir = new File(c.getFilesDir(), "tessdata");
      if (!dir.exists()) dir.mkdirs();
      for (String f : c.getAssets().list("tessdata")) {
        File out = new File(dir, f);
        if (out.exists() && out.length() > 1000) continue;
        InputStream in = c.getAssets().open("tessdata/" + f);
        OutputStream os = new FileOutputStream(out);
        byte[] buf = new byte[65536]; int n;
        while ((n = in.read(buf)) > 0) os.write(buf, 0, n);
        os.close(); in.close();
      }
      TessBaseAPI a = new TessBaseAPI();
      if (!a.init(c.getFilesDir().getAbsolutePath(), "rus+eng")) { a.recycle(); return false; }
      a.setPageSegMode(TessBaseAPI.PageSegMode.PSM_AUTO);
      a.setVariable("preserve_interword_spaces", "1");
      a.setVariable("user_defined_dpi", "300");
      api = a;
      return true;
    } catch (Exception e) { return false; }
  }

  static synchronized String recognize(Context c, Bitmap b) {
    if (!ensure(c)) return null;
    try {
      api.setImage(b);
      String t = api.getUTF8Text();
      api.clear();
      return t;
    } catch (Exception e) { return null; }
  }

  static synchronized void shutdown() {
    if (api != null) { api.recycle(); api = null; }
  }
}
EOF_TESS

cat > app/src/main/java/ru/raspisanie/app/Importer.java <<'EOF_IMPORTER'
package ru.raspisanie.app;

import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.ColorMatrix;
import android.graphics.ColorMatrixColorFilter;
import android.graphics.Matrix;
import android.graphics.Paint;
import android.graphics.pdf.PdfRenderer;
import android.media.ExifInterface;
import android.net.Uri;
import android.os.ParcelFileDescriptor;
import android.util.Xml;
import com.tom_roush.pdfbox.pdmodel.PDDocument;
import com.tom_roush.pdfbox.text.PDFTextStripper;
import org.json.JSONArray;
import org.json.JSONObject;
import org.xmlpull.v1.XmlPullParser;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.io.StringReader;
import java.nio.ByteBuffer;
import java.nio.charset.CharacterCodingException;
import java.nio.charset.Charset;
import java.nio.charset.CharsetDecoder;
import java.nio.charset.CodingErrorAction;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Locale;
import java.util.zip.ZipEntry;
import java.util.zip.ZipInputStream;

public class Importer {
  final MainActivity act;
  volatile boolean busy = false;
  volatile boolean cancelled = false;

  Importer(MainActivity a) { act = a; }

  void cancel() { cancelled = true; }

  void progress(int pct, String stage) { act.js("window.__importProgress(" + pct + "," + JSONObject.quote(stage) + ")"); }

  void deliver(JSONObject o) { act.deliverImport(o); }

  JSONObject err(String msg) {
    JSONObject o = new JSONObject();
    try { o.put("error", msg); } catch (Exception ignored) {}
    return o;
  }

  void start(final Uri uri, final String mime) {
    if (busy) { deliver(err("Распознавание уже идёт — подожди немного")); return; }
    busy = true; cancelled = false;
    new Thread(() -> {
      long t0 = System.currentTimeMillis();
      JSONObject res;
      try {
        progress(4, "Чтение файла");
        byte[] bytes = readBytes(uri);
        if (bytes == null || bytes.length == 0) res = err("Файл пустой или недоступен");
        else if (bytes.length > 30 * 1024 * 1024) res = err("Файл больше 30 МБ — попробуй один скрин");
        else res = process(bytes, mime, uri);
        if (res != null && !res.has("error")) {
          res.put("ms", System.currentTimeMillis() - t0);
          res.put("name", uri.getLastPathSegment() == null ? "Файл" : uri.getLastPathSegment());
        }
      } catch (Exception e) {
        res = err("Не удалось прочитать файл: " + e.getMessage());
      }
      busy = false;
      deliver(res);
    }).start();
  }

  byte[] readBytes(Uri uri) throws Exception {
    InputStream in = act.getContentResolver().openInputStream(uri);
    if (in == null) return null;
    ByteArrayOutputStream out = new ByteArrayOutputStream();
    byte[] buf = new byte[65536]; int n;
    while ((n = in.read(buf)) > 0) out.write(buf, 0, n);
    in.close();
    return out.toByteArray();
  }

  JSONObject process(byte[] b, String mime, Uri uri) throws Exception {
    String path = uri.getPath() == null ? "" : uri.getPath().toLowerCase(Locale.ROOT);
    boolean pdf = b.length > 4 && b[0] == '%' && b[1] == 'P' && b[2] == 'D' && b[3] == 'F';
    boolean zip = b.length > 2 && b[0] == 'P' && b[1] == 'K';
    String m = mime == null ? "" : mime;
    if (pdf || m.equals("application/pdf") || path.endsWith(".pdf")) return fromPdf(b);
    if (zip) {
      JSONObject x = fromXlsx(b);
      if (x != null) return x;
    }
    String head = new String(b, 0, Math.min(b.length, 512), StandardCharsets.UTF_8).trim();
    if (head.startsWith("{") && head.contains("\"schedule\"")) {
      JSONObject o = new JSONObject();
      o.put("kind", "backup");
      o.put("text", decodeText(b));
      return o;
    }
    if (m.startsWith("image/") || path.matches(".*\\.(jpg|jpeg|png|webp|bmp|heic)$")) return fromImage(b, uri);
    String text = decodeText(b);
    if (text != null && text.trim().length() > 3) {
      JSONObject o = new JSONObject();
      if (text.contains(";") || text.contains("\t") || (text.split("\n").length > 2 && text.split("\n")[0].split(",").length > 2)) {
        JSONArray rows = csvRows(text);
        if (rows.length() > 1) { o.put("kind", "table"); o.put("rows", rows); return o; }
      }
      o.put("kind", "text"); o.put("text", text);
      return o;
    }
    return fromImage(b, uri);
  }

  String decodeText(byte[] b) {
    try {
      CharsetDecoder d = StandardCharsets.UTF_8.newDecoder()
        .onMalformedInput(CodingErrorAction.REPORT).onUnmappableCharacter(CodingErrorAction.REPORT);
      return d.decode(ByteBuffer.wrap(b)).toString();
    } catch (CharacterCodingException e) {
      return new String(b, Charset.forName("windows-1251"));
    }
  }

  JSONArray csvRows(String text) throws Exception {
    String first = text.split("\n")[0];
    String sep = first.contains("\t") ? "\t" : (first.split(";", -1).length > first.split(",", -1).length ? ";" : ",");
    JSONArray rows = new JSONArray();
    for (String line : text.split("\r?\n")) {
      if (line.trim().isEmpty()) continue;
      JSONArray r = new JSONArray();
      for (String cell : line.split(sep, -1)) r.put(cell.trim().replaceAll("^\"|\"$", ""));
      rows.put(r);
      if (rows.length() >= 200) break;
    }
    return rows;
  }

  JSONObject fromPdf(byte[] b) {
    JSONObject o = new JSONObject();
    try {
      progress(12, "PDF: извлечение текста");
      PDDocument doc = PDDocument.load(b);
      PDFTextStripper stripper = new PDFTextStripper();
      stripper.setSortByPosition(true);
      String text = stripper.getText(doc);
      doc.close();
      if (text != null && text.replaceAll("\\s", "").length() >= 40) {
        o.put("kind", "text"); o.put("text", text); o.put("engine", "pdf-текст");
        return o;
      }
    } catch (Exception ignored) {}
    try {
      progress(20, "PDF: страницы → OCR");
      File tmp = new File(act.getCacheDir(), "import.pdf");
      FileOutputStream fo = new FileOutputStream(tmp); fo.write(b); fo.close();
      ParcelFileDescriptor pfd = ParcelFileDescriptor.open(tmp, ParcelFileDescriptor.MODE_READ_ONLY);
      PdfRenderer renderer = new PdfRenderer(pfd);
      StringBuilder all = new StringBuilder();
      int pages = Math.min(renderer.getPageCount(), 6);
      for (int i = 0; i < pages; i++) {
        if (cancelled) { renderer.close(); pfd.close(); tmp.delete(); return err("Отменено"); }
        progress(20 + (i * 70) / pages, "OCR: страница " + (i + 1) + " из " + pages);
        PdfRenderer.Page page = renderer.openPage(i);
        float scale = Math.min(3f, 2000f / page.getWidth());
        Bitmap bmp = Bitmap.createBitmap(Math.round(page.getWidth() * scale),
          Math.round(page.getHeight() * scale), Bitmap.Config.ARGB_8888);
        Canvas cv = new Canvas(bmp); cv.drawColor(Color.WHITE);
        page.render(bmp, null, null, PdfRenderer.Page.RENDER_MODE_FOR_DISPLAY);
        page.close();
        String t = Tess.recognize(act, bmp);
        bmp.recycle();
        if (t != null) all.append(t).append('\n');
      }
      renderer.close(); pfd.close(); tmp.delete();
      if (all.toString().replaceAll("\\s", "").length() < 10) return err("В PDF не нашлось текста. Попробуй фото получше или введи вручную.");
      o.put("kind", "text"); o.put("text", all.toString()); o.put("engine", "OCR");
      return o;
    } catch (Exception e) {
      return err("PDF не открылся: " + e.getMessage());
    }
  }

  JSONObject fromImage(byte[] b, Uri uri) {
    try {
      progress(15, "Фото: подготовка");
      int rot = 0;
      try {
        InputStream es = act.getContentResolver().openInputStream(uri);
        if (es != null) {
          ExifInterface ex = new ExifInterface(es);
          int o = ex.getAttributeInt(ExifInterface.TAG_ORIENTATION, ExifInterface.ORIENTATION_NORMAL);
          if (o == ExifInterface.ORIENTATION_ROTATE_90) rot = 90;
          else if (o == ExifInterface.ORIENTATION_ROTATE_180) rot = 180;
          else if (o == ExifInterface.ORIENTATION_ROTATE_270) rot = 270;
          es.close();
        }
      } catch (Exception ignored) {}
      BitmapFactory.Options bo = new BitmapFactory.Options(); bo.inJustDecodeBounds = true;
      BitmapFactory.decodeByteArray(b, 0, b.length, bo);
      int sample = 1;
      while (Math.max(bo.outWidth, bo.outHeight) / sample > 2400) sample *= 2;
      BitmapFactory.Options o2 = new BitmapFactory.Options(); o2.inSampleSize = sample;
      Bitmap src = BitmapFactory.decodeByteArray(b, 0, b.length, o2);
      if (src == null) return err("Это не похоже на картинку. Отправь фото, PDF или XLSX.");
      Matrix mx = new Matrix(); if (rot != 0) mx.postRotate(rot);
      Bitmap rotated = Bitmap.createBitmap(src, 0, 0, src.getWidth(), src.getHeight(), mx, true);
      if (rotated != src) src.recycle();
      Bitmap gray = Bitmap.createBitmap(rotated.getWidth(), rotated.getHeight(), Bitmap.Config.ARGB_8888);
      Canvas cv = new Canvas(gray);
      Paint p = new Paint();
      ColorMatrix cm = new ColorMatrix(); cm.setSaturation(0);
      ColorMatrix contrast = new ColorMatrix(new float[]{
        1.15f, 0, 0, 0, -18, 0, 1.15f, 0, 0, -18, 0, 0, 1.15f, 0, -18, 0, 0, 0, 1, 0});
      cm.postConcat(contrast);
      p.setColorFilter(new ColorMatrixColorFilter(cm));
      cv.drawBitmap(rotated, 0, 0, p);
      rotated.recycle();
      progress(35, "OCR: распознавание текста (рус)");
      String t = Tess.recognize(act, gray);
      gray.recycle();
      if (t == null) return err("OCR не запустился. Переустанови приложение или введи расписание текстом.");
      if (t.replaceAll("\\s", "").length() < 6) return err("На фото почти нет текста. Сфоткай расписание крупнее и ровнее.");
      JSONObject o = new JSONObject();
      o.put("kind", "text"); o.put("text", t); o.put("engine", "OCR фото");
      return o;
    } catch (Exception e) {
      return err("Фото не открылось: " + e.getMessage());
    }
  }

  JSONObject fromXlsx(byte[] b) {
    try {
      progress(15, "XLSX: чтение таблицы");
      HashMap<String, byte[]> entries = new HashMap<>();
      ZipInputStream zis = new ZipInputStream(new ByteArrayInputStream(b));
      ZipEntry e;
      while ((e = zis.getNextEntry()) != null) {
        String n = e.getName();
        if (n.equals("xl/sharedStrings.xml") || n.equals("xl/workbook.xml")
            || n.equals("xl/_rels/workbook.xml.rels") || n.matches("xl/worksheets/sheet\\d+\\.xml")) {
          ByteArrayOutputStream out = new ByteArrayOutputStream();
          byte[] buf = new byte[32768]; int r;
          while ((r = zis.read(buf)) > 0) out.write(buf, 0, r);
          entries.put(n, out.toByteArray());
        }
      }
      zis.close();
      if (!entries.containsKey("xl/workbook.xml")) return null;
      ArrayList<String> shared = new ArrayList<>();
      if (entries.containsKey("xl/sharedStrings.xml")) {
        XmlPullParser p = newParser();
        p.setInput(new StringReader(new String(entries.get("xl/sharedStrings.xml"), StandardCharsets.UTF_8)));
        StringBuilder si = null;
        int ev;
        while ((ev = p.next()) != XmlPullParser.END_DOCUMENT) {
          if (ev == XmlPullParser.START_TAG && p.getName().equals("si")) si = new StringBuilder();
          else if (ev == XmlPullParser.START_TAG && p.getName().equals("t") && si != null) si.append(p.nextText());
          else if (ev == XmlPullParser.END_TAG && p.getName().equals("si") && si != null) { shared.add(si.toString()); si = null; }
        }
      }
      String sheetFile = "xl/worksheets/sheet1.xml";
      String firstId = null;
      {
        XmlPullParser p = newParser();
        p.setInput(new StringReader(new String(entries.get("xl/workbook.xml"), StandardCharsets.UTF_8)));
        int ev;
        while ((ev = p.next()) != XmlPullParser.END_DOCUMENT) {
          if (ev == XmlPullParser.START_TAG && p.getName().equals("sheet")) {
            for (int i = 0; i < p.getAttributeCount(); i++)
              if (p.getAttributeName(i).equals("id")) firstId = p.getAttributeValue(i);
            break;
          }
        }
      }
      if (firstId != null && entries.containsKey("xl/_rels/workbook.xml.rels")) {
        XmlPullParser p = newParser();
        p.setInput(new StringReader(new String(entries.get("xl/_rels/workbook.xml.rels"), StandardCharsets.UTF_8)));
        int ev;
        while ((ev = p.next()) != XmlPullParser.END_DOCUMENT) {
          if (ev == XmlPullParser.START_TAG && p.getName().equals("Relationship")) {
            String rid = null, target = null;
            for (int i = 0; i < p.getAttributeCount(); i++) {
              if (p.getAttributeName(i).equals("Id")) rid = p.getAttributeValue(i);
              if (p.getAttributeName(i).equals("Target")) target = p.getAttributeValue(i);
            }
            if (firstId.equals(rid) && target != null) {
              target = target.replaceFirst("^/+", "");
              if (!target.startsWith("xl/")) target = "xl/" + target;
              if (entries.containsKey(target)) sheetFile = target;
            }
          }
        }
      }
      byte[] sheet = entries.get(sheetFile);
      if (sheet == null) sheet = entries.get("xl/worksheets/sheet1.xml");
      if (sheet == null) return null;
      JSONArray rows = new JSONArray();
      XmlPullParser p = newParser();
      p.setInput(new StringReader(new String(sheet, StandardCharsets.UTF_8)));
      JSONArray row = null;
      int colIdx = 0; String type = null; boolean inV = false, inT = false;
      StringBuilder val = new StringBuilder();
      int ev;
      while ((ev = p.next()) != XmlPullParser.END_DOCUMENT) {
        if (ev == XmlPullParser.START_TAG) {
          String n = p.getName();
          if (n.equals("row")) { row = new JSONArray(); colIdx = 0; }
          else if (n.equals("c")) {
            type = null; String ref = null;
            for (int i = 0; i < p.getAttributeCount(); i++) {
              if (p.getAttributeName(i).equals("t")) type = p.getAttributeValue(i);
              if (p.getAttributeName(i).equals("r")) ref = p.getAttributeValue(i);
            }
            int target = ref != null ? colFromRef(ref) : colIdx;
            if (row != null) while (row.length() < target) row.put("");
            colIdx = target;
            val.setLength(0);
          }
          else if (n.equals("v")) inV = true;
          else if (n.equals("t")) inT = true;
        } else if (ev == XmlPullParser.TEXT) {
          if (inV || inT) val.append(p.getText());
        } else if (ev == XmlPullParser.END_TAG) {
          String n = p.getName();
          if (n.equals("v")) inV = false;
          else if (n.equals("t")) inT = false;
          else if (n.equals("c") && row != null) {
            String v = val.toString().trim();
            if ("s".equals(type)) {
              try { v = shared.get(Integer.parseInt(v)); } catch (Exception ex) { v = ""; }
            }
            if (row.length() > colIdx) row.put(colIdx, v); else row.put(v);
            colIdx++;
          }
          else if (n.equals("row") && row != null) {
            boolean any = false;
            for (int i = 0; i < row.length(); i++) if (!row.optString(i).trim().isEmpty()) { any = true; break; }
            if (any) rows.put(row);
            row = null;
            if (rows.length() >= 200) break;
          }
        }
      }
      if (rows.length() == 0) return null;
      progress(70, "Таблица прочитана");
      JSONObject o = new JSONObject();
      o.put("kind", "table"); o.put("rows", rows); o.put("engine", "XLSX");
      return o;
    } catch (Exception ex) { return null; }
  }

  static XmlPullParser newParser() throws Exception {
    XmlPullParser p = Xml.newPullParser();
    p.setFeature(XmlPullParser.FEATURE_PROCESS_NAMESPACES, false);
    return p;
  }

  static int colFromRef(String ref) {
    int c = 0;
    for (int i = 0; i < ref.length(); i++) {
      char ch = ref.charAt(i);
      if (ch >= 'A' && ch <= 'Z') c = c * 26 + (ch - 'A' + 1);
      else break;
    }
    return Math.max(0, c - 1);
  }
}
EOF_IMPORTER

cat > app/src/main/java/ru/raspisanie/app/MainActivity.java <<'EOF_MAIN'
package ru.raspisanie.app;

import android.app.Activity;
import android.appwidget.AppWidgetManager;
import android.content.ClipData;
import android.content.ClipboardManager;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.graphics.Color;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.os.VibrationEffect;
import android.os.Vibrator;
import android.view.View;
import android.webkit.JavascriptInterface;
import android.webkit.WebChromeClient;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import com.tom_roush.pdfbox.android.PDFBoxResourceLoader;
import org.json.JSONObject;

public class MainActivity extends Activity {
  WebView web;
  Importer importer;
  volatile boolean webReady = false;
  String pendingImport = null;
  static final int REQ_FILE = 101, REQ_IMAGE = 102;

  @Override protected void onCreate(Bundle b) {
    super.onCreate(b);
    PDFBoxResourceLoader.init(getApplicationContext());
    importer = new Importer(this);
    web = new WebView(this);
    WebSettings ws = web.getSettings();
    ws.setJavaScriptEnabled(true);
    ws.setDomStorageEnabled(true);
    ws.setAllowFileAccess(true);
    ws.setAllowContentAccess(true);
    ws.setSupportZoom(false);
    ws.setBuiltInZoomControls(false);
    ws.setTextZoom(100);
    ws.setCacheMode(WebSettings.LOAD_DEFAULT);
    web.setBackgroundColor(Color.parseColor("#0B0F1E"));
    web.setOverScrollMode(View.OVER_SCROLL_NEVER);
    web.addJavascriptInterface(new Bridge(), "AndroidBridge");
    web.setWebViewClient(new WebViewClient() {
      @Override public void onPageFinished(WebView v, String url) {
        webReady = true;
        flushPending();
      }
      @Override public boolean shouldOverrideUrlLoading(WebView v, String url) {
        return !url.startsWith("file:///android_asset/");
      }
    });
    web.setWebChromeClient(new WebChromeClient());
    setContentView(web);
    handleShare(getIntent());
    web.loadUrl("file:///android_asset/index.html");
  }

  @Override protected void onNewIntent(Intent i) {
    super.onNewIntent(i);
    handleShare(i);
  }

  @Override protected void onResume() {
    super.onResume();
    WidgetProvider.refreshAll(this);
  }

  void handleShare(Intent i) {
    if (i == null || !Intent.ACTION_SEND.equals(i.getAction())) return;
    Uri uri = i.getParcelableExtra(Intent.EXTRA_STREAM);
    if (uri != null) importer.start(uri, i.getType());
  }

  void js(final String script) {
    runOnUiThread(() -> { if (webReady) web.evaluateJavascript(script, null); });
  }

  synchronized void deliverImport(JSONObject o) {
    String s = o == null ? "{\"error\":\"Пустой результат\"}" : o.toString();
    if (webReady) js("window.__importResult(" + s + ")");
    else pendingImport = s;
  }

  synchronized void flushPending() {
    if (pendingImport != null) {
      js("window.__importResult(" + pendingImport + ")");
      pendingImport = null;
    }
  }

  @Override protected void onActivityResult(int req, int res, Intent data) {
    super.onActivityResult(req, res, data);
    if (res == RESULT_OK && data != null && data.getData() != null && (req == REQ_FILE || req == REQ_IMAGE)) {
      importer.start(data.getData(), req == REQ_IMAGE ? "image/*" : getContentResolver().getType(data.getData()));
    }
  }

  @Override public void onBackPressed() {
    if (web != null && web.canGoBack()) web.goBack();
    else super.onBackPressed();
  }

  @Override protected void onDestroy() {
    Tess.shutdown();
    if (web != null) web.destroy();
    super.onDestroy();
  }

  class Bridge {
    @JavascriptInterface public String getData() { return Store.load(MainActivity.this); }
    @JavascriptInterface public boolean saveData(String json) { return Store.save(MainActivity.this, json); }

    @JavascriptInterface public String consumePending() {
      synchronized (MainActivity.this) {
        String p = pendingImport; pendingImport = null;
        return p == null ? "" : p;
      }
    }

    @JavascriptInterface public void pickFile() {
      Intent i = new Intent(Intent.ACTION_OPEN_DOCUMENT);
      i.addCategory(Intent.CATEGORY_OPENABLE);
      i.setType("*/*");
      i.putExtra(Intent.EXTRA_MIME_TYPES, new String[]{
        "application/pdf", "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
        "application/json", "text/csv", "text/plain", "application/octet-stream", "image/*"});
      runOnUiThread(() -> { try { startActivityForResult(i, REQ_FILE); } catch (Exception ignored) {} });
    }

    @JavascriptInterface public void pickImage() {
      Intent i = new Intent(Intent.ACTION_OPEN_DOCUMENT);
      i.addCategory(Intent.CATEGORY_OPENABLE);
      i.setType("image/*");
      runOnUiThread(() -> { try { startActivityForResult(i, REQ_IMAGE); } catch (Exception ignored) {} });
    }

    @JavascriptInterface public void cancelImport() { importer.cancel(); }

    @JavascriptInterface public void shareText(String title, String text) {
      Intent i = new Intent(Intent.ACTION_SEND);
      i.setType("text/plain");
      i.putExtra(Intent.EXTRA_TEXT, text);
      startActivity(Intent.createChooser(i, title));
    }

    @JavascriptInterface public void clipboard(String text) {
      ClipboardManager cm = (ClipboardManager) getSystemService(Context.CLIPBOARD_SERVICE);
      if (cm != null) cm.setPrimaryClip(ClipData.newPlainText("Расписание", text));
    }

    @JavascriptInterface public String pinWidget() {
      JSONObject o = new JSONObject();
      try {
        if (Build.VERSION.SDK_INT >= 26) {
          AppWidgetManager m = AppWidgetManager.getInstance(MainActivity.this);
          if (m.isRequestPinAppWidgetSupported()) {
            m.requestPinAppWidget(new ComponentName(MainActivity.this, WidgetProvider.class), null, null);
            o.put("supported", true); o.put("launched", true);
            return o.toString();
          }
        }
        o.put("supported", false);
      } catch (Exception e) {
        try { o.put("supported", false); } catch (Exception ignored) {}
      }
      return o.toString();
    }

    @JavascriptInterface public void setBars(String hex, boolean darkIcons) {
      runOnUiThread(() -> {
        try {
          int c = Color.parseColor(hex);
          getWindow().setStatusBarColor(c);
          getWindow().setNavigationBarColor(c);
          View d = getWindow().getDecorView();
          int flags = darkIcons ? View.SYSTEM_UI_FLAG_LIGHT_STATUS_BAR : 0;
          if (Build.VERSION.SDK_INT >= 26 && darkIcons) flags |= View.SYSTEM_UI_FLAG_LIGHT_NAVIGATION_BAR;
          d.setSystemUiVisibility(flags);
        } catch (Exception ignored) {}
      });
    }

    @JavascriptInterface public void haptic(int ms) {
      try {
        Vibrator v = (Vibrator) getSystemService(Context.VIBRATOR_SERVICE);
        if (v == null || !v.hasVibrator()) return;
        if (Build.VERSION.SDK_INT >= 26) v.vibrate(VibrationEffect.createOneShot(ms, VibrationEffect.DEFAULT_AMPLITUDE));
        else v.vibrate(ms);
      } catch (Exception ignored) {}
    }

    @JavascriptInterface public String appInfo() {
      try {
        return "{\"version\":\"" + getPackageManager().getPackageInfo(getPackageName(), 0).versionName + "\",\"sdk\":" + Build.VERSION.SDK_INT + "}";
      } catch (Exception e) { return "{\"version\":\"1.0\",\"sdk\":0}"; }
    }
  }
}
EOF_MAIN

cat > app/src/main/assets/seed.json <<'EOF_SEED'
{
  "version": 1,
  "schedule": {
    "1": [
      {"id":"s1","name":"Разговоры о важном","room":"305","start":"","end":""},
      {"id":"s2","name":"Русский язык","room":"305","start":"","end":""},
      {"id":"s3","name":"Алгебра","room":"214","start":"","end":""},
      {"id":"s4","name":"Английский язык","room":"118","start":"","end":""},
      {"id":"s5","name":"История","room":"207","start":"","end":""},
      {"id":"s6","name":"Физкультура","room":"Спортзал","start":"","end":""}
    ],
    "2": [
      {"id":"s7","name":"Геометрия","room":"214","start":"","end":""},
      {"id":"s8","name":"Физика","room":"301","start":"","end":""},
      {"id":"s9","name":"Литература","room":"305","start":"","end":""},
      {"id":"s10","name":"Информатика","room":"121","start":"","end":""},
      {"id":"s11","name":"Биология","room":"209","start":"","end":""},
      {"id":"s12","name":"ОБЗР","room":"108","start":"","end":""}
    ],
    "3": [
      {"id":"s13","name":"Алгебра","room":"214","start":"","end":""},
      {"id":"s14","name":"Химия","room":"303","start":"","end":""},
      {"id":"s15","name":"Русский язык","room":"305","start":"","end":""},
      {"id":"s16","name":"География","room":"207","start":"","end":""},
      {"id":"s17","name":"Английский язык","room":"118","start":"","end":""},
      {"id":"s18","name":"Музыка","room":"104","start":"","end":""}
    ],
    "4": [
      {"id":"s19","name":"Физика","room":"301","start":"","end":""},
      {"id":"s20","name":"Геометрия","room":"214","start":"","end":""},
      {"id":"s21","name":"Обществознание","room":"207","start":"","end":""},
      {"id":"s22","name":"Литература","room":"305","start":"","end":""},
      {"id":"s23","name":"Технология","room":"Мастерская","start":"","end":""},
      {"id":"s24","name":"Физкультура","room":"Спортзал","start":"","end":""}
    ],
    "5": [
      {"id":"s25","name":"Алгебра","room":"214","start":"","end":""},
      {"id":"s26","name":"Информатика","room":"121","start":"","end":""},
      {"id":"s27","name":"Русский язык","room":"305","start":"","end":""},
      {"id":"s28","name":"История","room":"207","start":"","end":""},
      {"id":"s29","name":"ИЗО","room":"104","start":"","end":""},
      {"id":"s30","name":"Физкультура","room":"Спортзал","start":"","end":""}
    ],
    "6": [],
    "7": []
  },
  "bells": [
    {"start":"08:30","end":"09:15"},
    {"start":"09:25","end":"10:10"},
    {"start":"10:25","end":"11:10"},
    {"start":"11:25","end":"12:10"},
    {"start":"12:20","end":"13:05"},
    {"start":"13:15","end":"14:00"},
    {"start":"14:10","end":"14:55"}
  ],
  "overrides": {},
  "settings": {
    "preset":"neon","bg1":"#171C4A","bg2":"#3B1D6E","text":"#F2F4FF","accent":"#22D3EE",
    "angle":135,"radius":22,"alpha":0.94,"font":1.0,"mode":"auto",
    "header":true,"times":true,"rooms":true,"glow":true,"dim":true,"border":false
  },
  "meta": {"onboarded": false}
}
EOF_SEED

cat > app/src/main/assets/index.html <<'EOF_HTML'
<!DOCTYPE html>
<html lang="ru">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover, user-scalable=no">
<meta name="theme-color" content="#0B0F1E">
<title>Расписание</title>
<link rel="stylesheet" href="app.css">
</head>
<body>
<div class="mesh" aria-hidden="true"><i class="m1"></i><i class="m2"></i><i class="m3"></i><div class="grain"></div></div>
<div class="shell">
  <header class="top">
    <div class="logo" id="logoBox"></div>
    <div class="ttl"><h1>Расписание</h1><span id="topDate"></span></div>
    <button class="ibtn pin" data-act="pin" id="pinTop" aria-label="Добавить виджет"></button>
  </header>
  <main id="view"></main>
  <nav class="nav" id="nav"></nav>
  <div id="toasts"></div>
  <div id="modalWrap" class="hidden"></div>
  <div id="scan" class="hidden"></div>
  <div id="pop" class="hidden"></div>
</div>
<script src="app.js"></script>
</body>
</html>
EOF_HTML

cat > app/src/main/assets/app.css <<'EOF_CSS'
:root{
  --ink:#0B0F1E;--surf:#12182E;--surf2:#182040;--line:rgba(124,108,255,.16);
  --tx:#EEF1FF;--mut:#96A0C8;--dim:#5E6890;
  --cy:#22D3EE;--vi:#7C6CFF;--mg:#FF4D8D;--am:#FFB020;--li:#9BE15D;--rd:#FF5470;--gr:#2BD999;
  --acc:var(--cy);--r:18px;
}
*{box-sizing:border-box;margin:0;padding:0;-webkit-tap-highlight-color:transparent}
html,body{height:100%}
body{background:var(--ink);color:var(--tx);font:15px/1.45 Roboto,'Segoe UI',system-ui,sans-serif;overflow:hidden}
button,input,select,textarea{font:inherit;color:inherit}
button{background:none;border:0;cursor:pointer}
.mesh{position:fixed;inset:0;overflow:hidden;z-index:0}
.mesh i{position:absolute;border-radius:50%;filter:blur(70px);opacity:.5;animation:drift 26s ease-in-out infinite alternate}
.m1{width:60vmax;height:60vmax;left:-22vmax;top:-24vmax;background:radial-gradient(circle at 35% 35%,#3A2E8F,transparent 65%)}
.m2{width:52vmax;height:52vmax;right:-20vmax;top:6vmax;background:radial-gradient(circle at 60% 40%,#0E4C63,transparent 65%);animation-delay:-9s}
.m3{width:46vmax;height:46vmax;left:6vmax;bottom:-24vmax;background:radial-gradient(circle at 50% 50%,#5A1B44,transparent 65%);animation-delay:-17s}
@keyframes drift{from{transform:translate(0,0) scale(1)}to{transform:translate(6vmax,4vmax) scale(1.12)}}
.grain{position:absolute;inset:0;opacity:.055;background-image:url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='140' height='140'%3E%3Cfilter id='n'%3E%3CfeTurbulence type='fractalNoise' baseFrequency='0.9' numOctaves='2'/%3E%3C/filter%3E%3Crect width='140' height='140' filter='url(%23n)' opacity='0.6'/%3E%3C/svg%3E")}
.shell{position:relative;z-index:1;display:flex;flex-direction:column;height:100dvh;max-width:480px;margin:0 auto;background:rgba(11,15,30,.72);backdrop-filter:blur(2px)}
@media(min-width:768px){
  body{display:grid;place-items:center}
  .shell{height:min(880px,94vh);width:440px;border-radius:30px;border:1px solid var(--line);box-shadow:0 40px 120px rgba(0,0,0,.6),0 0 0 8px rgba(124,108,255,.05);overflow:hidden}
}
.top{flex:none;display:flex;align-items:center;gap:12px;padding:calc(env(safe-area-inset-top) + 14px) 16px 12px;border-bottom:1px solid var(--line);background:linear-gradient(180deg,rgba(18,24,46,.9),rgba(18,24,46,.55))}
.logo{width:40px;height:40px;flex:none;border-radius:13px;display:grid;place-items:center;background:linear-gradient(135deg,var(--vi),var(--cy));box-shadow:0 6px 18px rgba(60,80,220,.45)}
.logo svg{width:22px;height:22px;color:#fff}
.ttl{flex:1;min-width:0}
.ttl h1{font-size:18px;font-weight:800;letter-spacing:.3px;background:linear-gradient(90deg,#fff,#BFD9FF);-webkit-background-clip:text;background-clip:text;-webkit-text-fill-color:transparent}
.ttl span{font-size:11.5px;color:var(--mut);text-transform:capitalize}
.ibtn{width:42px;height:42px;flex:none;border-radius:13px;display:grid;place-items:center;border:1px solid var(--line);background:var(--surf);color:var(--acc);transition:transform .15s,box-shadow .2s}
.ibtn:active{transform:scale(.92)}
.ibtn.pin{background:linear-gradient(135deg,rgba(124,108,255,.28),rgba(34,211,238,.22));border-color:rgba(34,211,238,.4);box-shadow:0 4px 16px rgba(34,211,238,.18)}
.ibtn svg{width:20px;height:20px}
#view{flex:1;overflow-y:auto;overscroll-behavior:contain;padding:16px 16px 24px;scrollbar-width:thin;scrollbar-color:var(--vi) transparent}
#view::-webkit-scrollbar{width:5px}
#view::-webkit-scrollbar-track{background:transparent}
#view::-webkit-scrollbar-thumb{background:linear-gradient(var(--vi),var(--cy));border-radius:3px}
.nav{flex:none;display:flex;gap:4px;padding:8px 10px calc(env(safe-area-inset-bottom) + 10px);border-top:1px solid var(--line);background:rgba(14,19,38,.92);backdrop-filter:blur(14px)}
.nav button{flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;padding:7px 2px 5px;border-radius:14px;color:var(--dim);font-size:10.5px;font-weight:600;position:relative;transition:color .2s,background .25s}
.nav button svg{width:21px;height:21px}
.nav button.on{color:#fff;background:linear-gradient(135deg,rgba(124,108,255,.34),rgba(34,211,238,.2));box-shadow:inset 0 0 0 1px rgba(124,108,255,.35)}
.nav .dot{position:absolute;top:6px;right:calc(50% - 16px);width:7px;height:7px;border-radius:50%;background:var(--mg);box-shadow:0 0 8px var(--mg)}
.card{background:linear-gradient(165deg,var(--surf2),var(--surf));border:1px solid var(--line);border-radius:var(--r);padding:15px;margin-bottom:12px;animation:up .45s cubic-bezier(.2,.8,.25,1) both;animation-delay:var(--d,0s)}
@keyframes up{from{opacity:0;transform:translateY(14px)}to{opacity:1;transform:none}}
h2.sec{font-size:12px;font-weight:800;letter-spacing:1.4px;text-transform:uppercase;color:var(--mut);margin:18px 4px 10px;display:flex;align-items:center;gap:8px}
h2.sec::after{content:"";flex:1;height:1px;background:linear-gradient(90deg,var(--line),transparent)}
.hero{position:relative;overflow:hidden;padding:18px 16px}
.hero::before{content:"";position:absolute;inset:0;background:radial-gradient(120% 130% at 100% 0%,rgba(34,211,238,.16),transparent 55%),radial-gradient(120% 140% at 0% 100%,rgba(124,108,255,.2),transparent 55%);pointer-events:none}
.hero .k{font-size:11px;font-weight:800;letter-spacing:1.6px;text-transform:uppercase;color:var(--acc)}
.hero .nm{font-size:24px;font-weight:800;line-height:1.2;margin:6px 0 4px}
.hero .tm{font-size:13.5px;color:var(--mut)}
.hero .tm b{color:var(--tx)}
.pbar{height:6px;border-radius:3px;background:rgba(255,255,255,.09);margin-top:12px;overflow:hidden}
.pbar i{display:block;height:100%;border-radius:3px;background:linear-gradient(90deg,var(--vi),var(--cy));box-shadow:0 0 12px rgba(34,211,238,.6);transition:width .6s ease}
.chips{display:flex;gap:8px;flex-wrap:wrap;margin-top:12px}
.chip{font-size:11.5px;font-weight:600;color:var(--mut);padding:5px 10px;border-radius:20px;border:1px solid var(--line);background:rgba(255,255,255,.03)}
.chip.hot{color:var(--am);border-color:rgba(255,176,32,.4)}
.wstrip{display:flex;gap:6px;justify-content:space-between}
.wstrip button{flex:1;display:flex;flex-direction:column;align-items:center;gap:4px;padding:8px 2px;border-radius:13px;border:1px solid transparent;color:var(--dim);font-size:10.5px;font-weight:700;transition:all .2s}
.wstrip button .n{width:26px;height:26px;border-radius:50%;display:grid;place-items:center;font-size:11.5px;background:rgba(255,255,255,.05);color:var(--mut);position:relative}
.wstrip button.today{border-color:rgba(34,211,238,.45);background:rgba(34,211,238,.07);color:var(--cy)}
.wstrip button.today .n{background:linear-gradient(135deg,var(--vi),var(--cy));color:#fff;box-shadow:0 3px 10px rgba(34,211,238,.4)}
.wstrip button .n i{position:absolute;top:-2px;right:-2px;width:7px;height:7px;border-radius:50%;background:var(--am)}
.tl{position:relative}
.lrow{display:flex;gap:12px;padding:10px 8px;border-radius:14px;align-items:flex-start;position:relative;transition:background .2s}
.lrow.cur{background:linear-gradient(90deg,rgba(34,211,238,.12),rgba(124,108,255,.07));box-shadow:inset 0 0 0 1px rgba(34,211,238,.3)}
.lrow.past{opacity:.45}
.lrow .lt{flex:none;width:46px;text-align:right;font-size:12px;font-weight:700;color:var(--mut);padding-top:2px;line-height:1.5}
.lrow .lt small{display:block;font-weight:500;color:var(--dim);font-size:11px}
.lrow .ld{flex:none;width:12px;display:flex;flex-direction:column;align-items:center;padding-top:5px}
.lrow .ld i{width:10px;height:10px;border-radius:50%;background:var(--c,#7C6CFF);box-shadow:0 0 10px var(--c,#7C6CFF)}
.lrow .ld u{flex:1;width:2px;background:rgba(255,255,255,.08);margin-top:4px;min-height:16px}
.lrow .li{flex:1;min-width:0}
.lrow .li b{display:block;font-size:15px;font-weight:700}
.lrow .li span{font-size:12px;color:var(--mut)}
.lrow .st{flex:none;font-size:9.5px;font-weight:800;letter-spacing:1px;padding:4px 8px;border-radius:10px;margin-top:2px}
.st.now{color:#06222B;background:var(--cy);box-shadow:0 0 14px rgba(34,211,238,.5);animation:pulse 2s infinite}
.st.next{color:var(--am);border:1px solid rgba(255,176,32,.45)}
@keyframes pulse{0%,100%{box-shadow:0 0 8px rgba(34,211,238,.4)}50%{box-shadow:0 0 20px rgba(34,211,238,.8)}}
.nowline{display:flex;align-items:center;gap:8px;margin:2px 0;color:var(--rd);font-size:11px;font-weight:800}
.nowline::after{content:"";flex:1;height:2px;background:linear-gradient(90deg,var(--rd),transparent);border-radius:1px}
.nowline i{width:8px;height:8px;border-radius:50%;background:var(--rd);box-shadow:0 0 10px var(--rd);animation:pulse 1.6s infinite}
.empty{text-align:center;padding:28px 10px;color:var(--mut)}
.empty svg{width:74px;height:74px;color:var(--vi);opacity:.9;margin-bottom:10px}
.empty b{display:block;font-size:17px;color:var(--tx);margin-bottom:4px}
.btn{display:inline-flex;align-items:center;justify-content:center;gap:8px;padding:12px 18px;border-radius:14px;font-weight:700;font-size:14px;border:1px solid var(--line);background:var(--surf2);color:var(--tx);transition:transform .15s,filter .2s;min-height:46px}
.btn:active{transform:scale(.96)}
.btn svg{width:18px;height:18px}
.btn.pri{background:linear-gradient(135deg,var(--vi),#4C5BE8 55%,var(--cy));border:0;color:#fff;box-shadow:0 8px 24px rgba(80,90,230,.4)}
.btn.warn{color:var(--rd);border-color:rgba(255,84,112,.35)}
.btn.ghost{background:transparent}
.btn.sm{padding:8px 12px;min-height:38px;font-size:12.5px;border-radius:11px}
.btn.block{width:100%}
.btn[disabled]{opacity:.45;pointer-events:none}
.rowbtns{display:flex;gap:8px;flex-wrap:wrap}
.dtabs{display:flex;gap:5px;margin-bottom:12px;overflow-x:auto;padding-bottom:4px;scrollbar-width:none}
.dtabs::-webkit-scrollbar{display:none}
.dtabs button{flex:1;min-width:44px;padding:9px 4px;border-radius:12px;font-size:12.5px;font-weight:700;color:var(--dim);border:1px solid transparent;transition:all .2s}
.dtabs button.on{color:#fff;background:linear-gradient(135deg,rgba(124,108,255,.4),rgba(255,77,141,.22));border-color:rgba(124,108,255,.45)}
.dtabs button.today:not(.on){color:var(--cy)}
.search{display:flex;align-items:center;gap:9px;background:var(--surf);border:1px solid var(--line);border-radius:13px;padding:0 12px;margin-bottom:12px}
.search svg{width:17px;height:17px;color:var(--dim);flex:none}
.search input{flex:1;background:none;border:0;outline:0;padding:12px 0;font-size:14px;color:var(--tx)}
.search input::placeholder{color:var(--dim)}
.lcard{border:1px solid var(--line);border-radius:15px;background:var(--surf);margin-bottom:8px;overflow:hidden;animation:up .35s both;animation-delay:var(--d,0s)}
.lhead{display:flex;align-items:center;gap:10px;padding:11px 12px;width:100%;text-align:left}
.lhead .no{flex:none;width:24px;height:24px;border-radius:8px;display:grid;place-items:center;font-size:11.5px;font-weight:800;color:#0B0F1E;background:var(--c,#7C6CFF)}
.lhead .tx{flex:1;min-width:0}
.lhead .tx b{display:block;font-size:14.5px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.lhead .tx span{font-size:11.5px;color:var(--mut)}
.lhead .chev{flex:none;color:var(--dim);transition:transform .25s}
.lcard.open .chev{transform:rotate(180deg)}
.lbody{display:none;padding:4px 12px 12px;border-top:1px dashed var(--line)}
.lcard.open .lbody{display:block}
.fgrid{display:grid;grid-template-columns:1fr 1fr;gap:8px;margin-top:8px}
.fld{display:flex;flex-direction:column;gap:4px}
.fld.wide{grid-column:1/-1}
.fld label{font-size:10.5px;font-weight:700;letter-spacing:.8px;text-transform:uppercase;color:var(--dim)}
.fld input,.fld select{background:var(--surf2);border:1px solid var(--line);border-radius:10px;padding:10px 11px;font-size:14px;outline:0;color:var(--tx);width:100%;min-height:42px;color-scheme:dark}
.fld input:focus{border-color:var(--acc);box-shadow:0 0 0 3px rgba(34,211,238,.14)}
.lact{display:flex;gap:6px;margin-top:10px;align-items:center}
.lact .sp{flex:1}
.mini{width:36px;height:36px;border-radius:10px;display:grid;place-items:center;border:1px solid var(--line);background:var(--surf2);color:var(--mut);transition:transform .12s}
.mini:active{transform:scale(.9)}
.mini svg{width:16px;height:16px}
.mini.danger{color:var(--rd);border-color:rgba(255,84,112,.3)}
.mini.color{border:0;background:var(--c,#7C6CFF);box-shadow:0 0 10px var(--c,#7C6CFF)}
.banner{display:flex;gap:10px;align-items:center;padding:12px 14px;border-radius:14px;border:1px solid rgba(255,176,32,.4);background:linear-gradient(90deg,rgba(255,176,32,.13),rgba(255,176,32,.04));margin-bottom:12px;font-size:13px;animation:up .4s both}
.banner svg{width:19px;height:19px;color:var(--am);flex:none}
.banner .bt{flex:1}
.banner b{color:var(--am)}
.ovrchip{display:inline-flex;align-items:center;gap:7px;padding:8px 12px;border-radius:12px;border:1px solid rgba(255,176,32,.35);background:rgba(255,176,32,.08);font-size:12.5px;font-weight:700;color:var(--am);margin:0 6px 8px 0}
.ovrchip.today{box-shadow:0 0 0 2px rgba(255,176,32,.35)}
.ovrchip small{color:var(--mut);font-weight:600}
.srcgrid{display:grid;grid-template-columns:1fr 1fr;gap:10px}
.src{position:relative;overflow:hidden;text-align:left;padding:16px 14px;border-radius:16px;border:1px solid var(--line);background:linear-gradient(160deg,var(--surf2),var(--surf));transition:transform .15s,border-color .2s;min-height:118px}
.src:active{transform:scale(.96)}
.src svg{width:26px;height:26px;margin-bottom:10px}
.src b{display:block;font-size:14.5px;margin-bottom:3px}
.src span{font-size:11.5px;color:var(--mut);line-height:1.35;display:block}
.src.f svg{color:var(--cy)}.src.p svg{color:var(--mg)}.src.t svg{color:var(--li)}.src.b svg{color:var(--am)}
.src::after{content:"";position:absolute;right:-24px;top:-24px;width:80px;height:80px;border-radius:50%;background:radial-gradient(circle,rgba(124,108,255,.18),transparent 70%)}
textarea.manual{width:100%;min-height:150px;background:var(--surf);border:1px solid var(--line);border-radius:14px;padding:13px;font-size:13.5px;line-height:1.55;color:var(--tx);outline:0;resize:vertical;font-family:inherit}
textarea.manual:focus{border-color:var(--mg)}
.hint{font-size:12px;color:var(--mut);line-height:1.5;padding:11px 13px;border-radius:13px;background:rgba(34,211,238,.06);border:1px dashed rgba(34,211,238,.3)}
.hint b{color:var(--cy)}
.modes{display:grid;gap:8px}
.mode{display:flex;gap:11px;align-items:flex-start;text-align:left;padding:12px 13px;border-radius:14px;border:1px solid var(--line);background:var(--surf);transition:all .2s;width:100%}
.mode .rd{flex:none;width:18px;height:18px;border-radius:50%;border:2px solid var(--dim);margin-top:2px;transition:all .2s}
.mode.on{border-color:rgba(255,77,141,.55);background:linear-gradient(90deg,rgba(255,77,141,.1),rgba(124,108,255,.06))}
.mode.on .rd{border-color:var(--mg);background:radial-gradient(circle,var(--mg) 45%,transparent 50%);box-shadow:0 0 10px rgba(255,77,141,.5)}
.mode b{font-size:13.5px;display:block}
.mode span{font-size:11.5px;color:var(--mut)}
.rgrp{border:1px solid var(--line);border-radius:15px;background:var(--surf);margin-bottom:10px;overflow:hidden}
.rgrp .gh{display:flex;align-items:center;gap:8px;padding:10px 12px;background:rgba(124,108,255,.08);border-bottom:1px solid var(--line)}
.rgrp .gh select{flex:1;background:var(--surf2);border:1px solid var(--line);border-radius:9px;padding:7px 9px;font-size:13px;font-weight:700;color:var(--tx);outline:0;color-scheme:dark}
.rgrp .gh small{color:var(--mut);font-size:11px}
.rrow{display:grid;grid-template-columns:1fr 62px 62px 64px 32px;gap:5px;padding:7px 10px;align-items:center;border-bottom:1px dashed rgba(124,108,255,.1)}
.rrow:last-child{border-bottom:0}
.rrow input{background:var(--surf2);border:1px solid transparent;border-radius:8px;padding:8px 7px;font-size:12.5px;color:var(--tx);outline:0;width:100%;min-width:0;color-scheme:dark}
.rrow input:focus{border-color:var(--mg)}
.rrow .mini{width:30px;height:30px}
pre.raw{white-space:pre-wrap;word-break:break-word;font-size:11.5px;line-height:1.5;color:var(--mut);background:var(--ink);border:1px solid var(--line);border-radius:12px;padding:12px;max-height:260px;overflow-y:auto;scrollbar-width:thin;scrollbar-color:var(--mg) transparent}
pre.raw::-webkit-scrollbar{width:5px}
pre.raw::-webkit-scrollbar-thumb{background:var(--mg);border-radius:3px}
.wprevWrap{position:sticky;top:-16px;z-index:5;margin:-16px -16px 14px;padding:16px 16px 12px;background:linear-gradient(180deg,rgba(11,15,30,.97) 78%,transparent);backdrop-filter:blur(6px)}
.wall{border-radius:22px;padding:22px 16px;transition:background .4s;position:relative;overflow:hidden}
.wall.w0{background:linear-gradient(140deg,#26304F,#3D2C55 45%,#1C3B4A)}
.wall.w1{background:linear-gradient(140deg,#5B7391,#8FA3BC 50%,#4E6E8E)}
.wall.w2{background:radial-gradient(130% 130% at 20% 10%,#F5D9A8,#E8927C 55%,#7C5BA6)}
.wall::after{content:"";position:absolute;inset:0;background-image:url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='120' height='120'%3E%3Cfilter id='n'%3E%3CfeTurbulence type='fractalNoise' baseFrequency='0.8'/%3E%3C/filter%3E%3Crect width='120' height='120' filter='url(%23n)' opacity='0.05'/%3E%3C/svg%3E");pointer-events:none}
.wprev{position:relative;transition:border-radius .2s;overflow:hidden;box-shadow:0 14px 34px rgba(0,0,0,.45)}
.wprev .wbg{position:absolute;inset:0;transition:opacity .2s}
.wprev .win{position:relative;padding:12px 14px}
.wprev .wh{display:flex;align-items:baseline;gap:6px;padding-bottom:6px}
.wprev .wh b{font-size:calc(15px*var(--wf,1));font-weight:800}
.wprev .wh span{font-size:calc(11px*var(--wf,1));opacity:.72}
.wprev .wh em{margin-left:auto;font-style:normal;font-size:calc(10px*var(--wf,1));font-weight:800}
.wprev .wr{display:flex;align-items:center;gap:8px;padding:5px 6px;border-radius:9px}
.wprev .wr .no{width:18px;font-size:calc(11px*var(--wf,1));opacity:.5;text-align:center;flex:none}
.wprev .wr .bar{width:3px;height:26px;border-radius:2px;flex:none}
.wprev .wr .tx{flex:1;min-width:0}
.wprev .wr .tx b{display:block;font-size:calc(14px*var(--wf,1));white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.wprev .wr .tx span{font-size:calc(11px*var(--wf,1));opacity:.72;display:block;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.wprev .wr .now{font-size:calc(9px*var(--wf,1));font-weight:800;letter-spacing:.8px;flex:none}
.wprev .wr.past{opacity:.45}
.wprev .wf{font-size:calc(11px*var(--wf,1));padding-top:6px;opacity:.85}
.wprev .big{font-size:calc(20px*var(--wf,1));font-weight:800;line-height:1.2;padding-top:2px}
.wprev .bt{font-size:calc(13px*var(--wf,1));padding-top:3px}
.wprev .bs{font-size:calc(12px*var(--wf,1));opacity:.72}
.walltag{position:absolute;top:8px;right:12px;z-index:2;font-size:9.5px;font-weight:800;letter-spacing:1px;color:rgba(255,255,255,.55);text-transform:uppercase}
.presetrow{display:flex;gap:8px;overflow-x:auto;padding-bottom:6px;scrollbar-width:none}
.presetrow::-webkit-scrollbar{display:none}
.preset{flex:none;width:74px;text-align:center;font-size:10.5px;font-weight:700;color:var(--mut)}
.preset i{display:block;height:46px;border-radius:13px;margin-bottom:5px;border:2px solid transparent;transition:all .2s;position:relative;overflow:hidden}
.preset i::after{content:"";position:absolute;left:9px;bottom:9px;width:22px;height:5px;border-radius:3px;background:var(--pa)}
.preset.on{color:#fff}
.preset.on i{border-color:#fff;box-shadow:0 0 14px rgba(255,255,255,.25);transform:translateY(-2px)}
.ctl{display:flex;align-items:center;gap:12px;padding:11px 0;border-bottom:1px dashed rgba(124,108,255,.12)}
.ctl:last-child{border-bottom:0}
.ctl .cl{flex:1;min-width:0}
.ctl .cl b{font-size:13.5px;display:block}
.ctl .cl span{font-size:11px;color:var(--mut)}
.ctl .cv{flex:none;font-size:12px;font-weight:800;color:var(--acc);min-width:46px;text-align:right}
input[type=range]{-webkit-appearance:none;appearance:none;width:100%;height:34px;background:none;outline:0}
input[type=range]::-webkit-slider-runnable-track{height:6px;border-radius:3px;background:linear-gradient(90deg,var(--vi),var(--cy))}
input[type=range]::-webkit-slider-thumb{-webkit-appearance:none;width:22px;height:22px;border-radius:50%;background:#fff;border:3px solid var(--vi);margin-top:-8px;box-shadow:0 2px 10px rgba(124,108,255,.6);transition:transform .15s}
input[type=range]:active::-webkit-slider-thumb{transform:scale(1.2)}
.rng{flex:1.4}
.tgl{flex:none;width:48px;height:28px;border-radius:15px;background:rgba(255,255,255,.1);position:relative;transition:background .25s;border:1px solid var(--line)}
.tgl::after{content:"";position:absolute;top:2px;left:2px;width:22px;height:22px;border-radius:50%;background:#8B94B8;transition:all .25s cubic-bezier(.2,.8,.3,1.2)}
.tgl.on{background:linear-gradient(90deg,var(--vi),var(--cy));border-color:transparent}
.tgl.on::after{left:22px;background:#fff;box-shadow:0 2px 8px rgba(0,0,0,.4)}
.cswatch{flex:none;width:44px;height:32px;border-radius:10px;border:2px solid rgba(255,255,255,.25);box-shadow:0 3px 10px rgba(0,0,0,.4);position:relative}
.cswatch::after{content:"";position:absolute;right:3px;bottom:3px;width:8px;height:8px;border-radius:50%;background:#fff;opacity:.8}
select.sel{background:var(--surf2);border:1px solid var(--line);border-radius:10px;padding:9px 11px;font-size:13px;font-weight:700;color:var(--tx);outline:0;color-scheme:dark}
#toasts{position:absolute;left:14px;right:14px;bottom:calc(env(safe-area-inset-bottom) + 84px);z-index:40;display:flex;flex-direction:column;gap:8px;pointer-events:none}
.toast{pointer-events:auto;display:flex;align-items:center;gap:10px;padding:12px 14px;border-radius:14px;background:rgba(22,29,56,.97);border:1px solid var(--line);box-shadow:0 12px 34px rgba(0,0,0,.5);font-size:13px;animation:tin .35s cubic-bezier(.2,.9,.3,1.2) both}
.toast svg{width:18px;height:18px;flex:none}
.toast.ok svg{color:var(--gr)}.toast.err svg{color:var(--rd)}.toast.info svg{color:var(--cy)}
.toast .tt{flex:1}
.toast button{flex:none;font-weight:800;font-size:12.5px;color:var(--am);padding:6px 8px;border-radius:8px;background:rgba(255,176,32,.12)}
@keyframes tin{from{opacity:0;transform:translateY(16px) scale(.95)}to{opacity:1;transform:none}}
.toast.bye{animation:tout .3s both}
@keyframes tout{to{opacity:0;transform:translateY(10px) scale(.95)}}
#modalWrap,#scan,#pop{position:absolute;inset:0;z-index:50;display:flex;align-items:flex-end;justify-content:center;background:rgba(5,8,18,.7);backdrop-filter:blur(6px);animation:fin .25s both}
#scan{align-items:center}
@keyframes fin{from{opacity:0}to{opacity:1}}
.hidden{display:none!important}
.sheet{width:100%;max-height:82%;overflow-y:auto;background:linear-gradient(180deg,#1A2142,#12182E);border-radius:24px 24px 0 0;border-top:1px solid rgba(124,108,255,.35);padding:20px 18px calc(env(safe-area-inset-bottom) + 20px);animation:sheetin .35s cubic-bezier(.2,.9,.25,1) both;scrollbar-width:thin;scrollbar-color:var(--vi) transparent}
.sheet::-webkit-scrollbar{width:5px}.sheet::-webkit-scrollbar-thumb{background:var(--vi);border-radius:3px}
@keyframes sheetin{from{transform:translateY(60px);opacity:0}to{transform:none;opacity:1}}
.sheet h3{font-size:17px;font-weight:800;margin-bottom:6px}
.sheet p{font-size:13px;color:var(--mut);line-height:1.55;margin-bottom:14px}
.sheet p b{color:var(--tx)}
.scard{width:min(320px,86%);text-align:center;background:linear-gradient(180deg,#1A2142,#12182E);border:1px solid rgba(124,108,255,.35);border-radius:22px;padding:26px 22px;animation:up .35s both}
.docscan{position:relative;width:74px;height:92px;margin:0 auto 16px;border-radius:10px;border:2px solid var(--vi);background:rgba(124,108,255,.08);overflow:hidden}
.docscan i{position:absolute;left:8px;right:8px;height:5px;border-radius:3px;background:rgba(255,255,255,.2)}
.docscan i:nth-child(1){top:14px}.docscan i:nth-child(2){top:28px;right:20px}.docscan i:nth-child(3){top:42px}.docscan i:nth-child(4){top:56px;right:26px}
.docscan::after{content:"";position:absolute;left:0;right:0;height:3px;background:linear-gradient(90deg,transparent,var(--cy),transparent);box-shadow:0 0 16px var(--cy);animation:scanline 1.5s ease-in-out infinite}
@keyframes scanline{0%,100%{top:6px}50%{top:80px}}
.scard b{font-size:15px;display:block;margin-bottom:4px}
.scard span{font-size:12px;color:var(--mut);display:block;min-height:18px}
.spct{font-size:26px;font-weight:800;background:linear-gradient(90deg,var(--vi),var(--cy));-webkit-background-clip:text;background-clip:text;-webkit-text-fill-color:transparent;margin:10px 0 6px}
.sbar{height:6px;border-radius:3px;background:rgba(255,255,255,.08);overflow:hidden;margin-bottom:16px}
.sbar i{display:block;height:100%;background:linear-gradient(90deg,var(--mg),var(--vi),var(--cy));border-radius:3px;transition:width .4s ease;box-shadow:0 0 12px rgba(255,77,141,.5)}
.pgrid{display:grid;grid-template-columns:repeat(6,1fr);gap:9px;margin:12px 0 14px}
.pgrid button{aspect-ratio:1;border-radius:12px;border:2px solid rgba(255,255,255,.16);transition:transform .15s}
.pgrid button:active{transform:scale(.88)}
.pgrid button.on{border-color:#fff;box-shadow:0 0 12px rgba(255,255,255,.4)}
.hexrow{display:flex;gap:8px}
.hexrow input{flex:1;background:var(--surf2);border:1px solid var(--line);border-radius:11px;padding:11px;font-size:14px;letter-spacing:1px;color:var(--tx);outline:0;text-transform:uppercase}
.coach{border-color:rgba(155,225,93,.3)}
.coach .step{display:flex;gap:11px;align-items:flex-start;padding:7px 0}
.coach .step i{flex:none;width:24px;height:24px;border-radius:50%;display:grid;place-items:center;font-style:normal;font-size:12px;font-weight:800;color:#0B0F1E;background:linear-gradient(135deg,var(--li),var(--cy))}
.coach .step div{font-size:13px;color:var(--mut);line-height:1.45}
.coach .step b{color:var(--tx)}
.foot{text-align:center;font-size:11px;color:var(--dim);padding:14px 0 6px}
.kbd{font-size:11px;color:var(--dim)}
.flex{display:flex;gap:8px;align-items:center}
.grow{flex:1}
.mt8{margin-top:8px}.mt12{margin-top:12px}.mb8{margin-bottom:8px}
.srch-hit{font-size:10.5px;font-weight:800;color:var(--mg);letter-spacing:.5px}
@media(prefers-reduced-motion:reduce){*,*::before,*::after{animation:none!important;transition:none!important}}
EOF_CSS

cat > app/src/main/assets/app.js <<'EOF_JS'
'use strict';
var A = window.AndroidBridge || null;
var D = null;
var UI = { tab:'today', day:isoDay(new Date()), expanded:null, ovrEdit:null, search:'', review:null, manual:'', manualOpen:false, wall:0, colorSlot:null, copyDay:null, scroll:{} };
var undoSnap = null, undoLabel = '';
var DAYS = {1:'Понедельник',2:'Вторник',3:'Среда',4:'Четверг',5:'Пятница',6:'Суббота',7:'Воскресенье'};
var DSHORT = {1:'Пн',2:'Вт',3:'Ср',4:'Чт',5:'Пт',6:'Сб',7:'Вс'};
var PAL8 = ['#7C6CFF','#FF6B6B','#35C7F0','#34F5C5','#9BE15D','#FFB020','#FF4D8D','#E8FF5C'];
var SUBJ = [['алгебр|геомет|матем','#7C6CFF'],['русск|литер','#FF6B6B'],['физик','#35C7F0'],['хими','#34F5C5'],['биол','#9BE15D'],['истор|общест','#FFB020'],['англ|нем|франц|яз','#FF4D8D'],['информ','#E8FF5C'],['физк','#FF8A3D'],['географ','#4DA6FF'],['обж|обзр','#FF5470'],['музык|изо|технолог','#C084FC']];
var SWATCHES = ['#7C6CFF','#5B5BD6','#22D3EE','#35C7F0','#34F5C5','#2BD999','#9BE15D','#E8FF5C','#FFB020','#FF8A3D','#FF5470','#FF4D8D','#C084FC','#F2F4FF','#FFFFFF','#0B0F1E','#171C4A','#3B1D6E','#06251F','#0B4D3C','#2A0F35','#7A1E4C','#FFF7E8','#2A2118'];
var PRESETS = [
  {id:'neon', n:'Неон', s:{bg1:'#171C4A',bg2:'#3B1D6E',text:'#F2F4FF',accent:'#22D3EE',angle:135}},
  {id:'space',n:'Космос',s:{bg1:'#0B1026',bg2:'#1E2A78',text:'#EDF1FF',accent:'#FF4D8D',angle:160}},
  {id:'mint', n:'Изумруд',s:{bg1:'#06251F',bg2:'#0B4D3C',text:'#EAFBF4',accent:'#34F5C5',angle:120}},
  {id:'sunset',n:'Закат',s:{bg1:'#2A0F35',bg2:'#7A1E4C',text:'#FFF2F6',accent:'#FFB020',angle:150}},
  {id:'paper',n:'Бумага',s:{bg1:'#FFF7E8',bg2:'#FFE2B8',text:'#2A2118',accent:'#E4572E',angle:135}},
  {id:'graph',n:'Графит',s:{bg1:'#101318',bg2:'#232A36',text:'#E8EDF5',accent:'#9BE15D',angle:110}},
  {id:'ocean',n:'Океан',s:{bg1:'#04223B',bg2:'#0A4C6E',text:'#EAF7FF',accent:'#35C7F0',angle:140}}
];
var DEF_SET = {preset:'neon',bg1:'#171C4A',bg2:'#3B1D6E',text:'#F2F4FF',accent:'#22D3EE',angle:135,radius:22,alpha:0.94,font:1.0,mode:'auto',header:true,times:true,rooms:true,glow:true,dim:true,border:false};
var DEF_BELLS = [{start:'08:30',end:'09:15'},{start:'09:25',end:'10:10'},{start:'10:25',end:'11:10'},{start:'11:25',end:'12:10'},{start:'12:20',end:'13:05'},{start:'13:15',end:'14:00'},{start:'14:10',end:'14:55'}];
var MON = ['января','февраля','марта','апреля','мая','июня','июля','августа','сентября','октября','ноября','декабря'];
var IC = {
  logo:'<rect x="3" y="4.5" width="18" height="16" rx="3.5"/><path d="M3 9.5h18M8 2.5v4M16 2.5v4M7.5 14h4M7.5 17h7"/>',
  today:'<circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 2.5"/>',
  week:'<rect x="3.5" y="3.5" width="7" height="7" rx="2"/><rect x="13.5" y="3.5" width="7" height="7" rx="2"/><rect x="3.5" y="13.5" width="7" height="7" rx="2"/><rect x="13.5" y="13.5" width="7" height="7" rx="2"/>',
  imp:'<path d="M12 15V4M8 8l4-4 4 4"/><path d="M4 15v3.5A2.5 2.5 0 0 0 6.5 21h11a2.5 2.5 0 0 0 2.5-2.5V15"/>',
  wid:'<path d="M4 7h10M18 7h2M4 12h4M12 12h8M4 17h13"/><circle cx="16" cy="7" r="2"/><circle cx="10" cy="12" r="2"/><circle cx="19" cy="17" r="2"/>',
  pin:'<path d="M12 3l2.4 4.9 5.4.8-3.9 3.8.9 5.4-4.8-2.5-4.8 2.5.9-5.4L4.2 8.7l5.4-.8z"/>',
  plus:'<path d="M12 5v14M5 12h14"/>',
  trash:'<path d="M4 7h16M9 7V4.5A1.5 1.5 0 0 1 10.5 3h3A1.5 1.5 0 0 1 15 4.5V7M6.5 7l1 12a2 2 0 0 0 2 1.8h5a2 2 0 0 0 2-1.8l1-12M10 11v6M14 11v6"/>',
  up:'<path d="M6 14l6-6 6 6"/>',
  down:'<path d="M6 10l6 6 6-6"/>',
  chev:'<path d="M7 10l5 5 5-5"/>',
  close:'<path d="M6 6l12 12M18 6L6 18"/>',
  check:'<path d="M4.5 12.5l5 5 10-11"/>',
  share:'<path d="M12 14V4M8.5 7L12 3.5 15.5 7"/><path d="M5 12v6.5A2.5 2.5 0 0 0 7.5 21h9a2.5 2.5 0 0 0 2.5-2.5V12"/>',
  file:'<path d="M6 3h8l4 4v14H6z"/><path d="M14 3v4h4M9 12h6M9 16h6"/>',
  image:'<rect x="3.5" y="4.5" width="17" height="15" rx="2.5"/><circle cx="9" cy="10" r="1.8"/><path d="M4.5 17.5l5-4.5 3.5 3 3-2.5 4 3.5"/>',
  text:'<path d="M5 6h14M5 10h14M5 14h9M5 18h6"/>',
  dice:'<rect x="4" y="4" width="16" height="16" rx="4"/><circle cx="9" cy="9" r="1.2" fill="currentColor" stroke="none"/><circle cx="15" cy="15" r="1.2" fill="currentColor" stroke="none"/><circle cx="15" cy="9" r="1.2" fill="currentColor" stroke="none"/><circle cx="9" cy="15" r="1.2" fill="currentColor" stroke="none"/>',
  reset:'<path d="M4 10a8 8 0 1 1 2 6.5"/><path d="M4 5v5h5"/>',
  search:'<circle cx="10.5" cy="10.5" r="6.5"/><path d="M15.5 15.5L21 21"/>',
  copy:'<rect x="8" y="8" width="12" height="12" rx="2.5"/><path d="M16 4H6.5A2.5 2.5 0 0 0 4 6.5V16"/>',
  undo:'<path d="M8 5L3.5 9.5 8 14"/><path d="M4 9.5h10a6 6 0 0 1 0 12h-3"/>',
  warn:'<path d="M12 3L2.5 20h19z"/><path d="M12 9.5v5M12 17.4v.2"/>',
  clock:'<circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 2.5"/>',
  cal:'<rect x="3" y="4.5" width="18" height="16" rx="3"/><path d="M3 9.5h18M8 2.5v4M16 2.5v4"/>',
  edit:'<path d="M4 20l1-4L16.5 4.5a2.1 2.1 0 0 1 3 3L8 19z"/><path d="M14.5 6.5l3 3"/>',
  back:'<path d="M14 6l-6 6 6 6"/>',
  spark:'<path d="M12 3l1.8 5.2L19 10l-5.2 1.8L12 17l-1.8-5.2L5 10l5.2-1.8z"/><path d="M19 16l.9 2.1L22 19l-2.1.9L19 22l-.9-2.1L16 19l2.1-.9z"/>',
  sun:'<circle cx="12" cy="12" r="4.5"/><path d="M12 2.5v3M12 18.5v3M2.5 12h3M18.5 12h3M5 5l2 2M17 17l2 2M19 5l-2 2M7 17l-2 2"/>'
};
function ic(n, s) {
  return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"' + (s ? ' style="width:' + s + 'px;height:' + s + 'px"' : '') + '>' + (IC[n] || '') + '</svg>';
}
function $(q, r) { return (r || document).querySelector(q); }
function esc(s) { return String(s == null ? '' : s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;').replace(/'/g,'&#39;'); }
function uid() { return 'l' + Date.now().toString(36) + Math.random().toString(36).slice(2, 7); }
function pad(n) { return (n < 10 ? '0' : '') + n; }
function isoDay(d) { return ((d.getDay() + 6) % 7) + 1; }
function localISO(d) { return d.getFullYear() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate()); }
function todayISO() { return localISO(new Date()); }
function parseISO(s) { var p = String(s).split('-'); return new Date(+p[0], +p[1] - 1, +p[2]); }
function shortD(s) { var d = parseISO(s); return pad(d.getDate()) + '.' + pad(d.getMonth() + 1); }
function ruLong(d) { return d.getDate() + ' ' + MON[d.getMonth()]; }
function hm(t) { if (!t) return -1; var m = String(t).match(/^(\d{1,2}):(\d{2})$/); return m ? (+m[1]) * 60 + (+m[2]) : -1; }
function mh(v) { return pad(Math.floor(v / 60)) + ':' + pad(v % 60); }
function nowMin() { var d = new Date(); return d.getHours() * 60 + d.getMinutes(); }
function clamp(v, a, b) { return Math.max(a, Math.min(b, v)); }
function hap(n) { if (A) try { A.haptic(n || 12); } catch (e) {} }
function throttle(fn, ms) { var t = null, args = null; return function () { args = arguments; if (t) return; t = setTimeout(function () { t = null; fn.apply(null, args); }, ms); }; }
function subjectColor(name) {
  var n = String(name || '').toLowerCase();
  for (var i = 0; i < SUBJ.length; i++) if (new RegExp('(' + SUBJ[i][0] + ')').test(n)) return SUBJ[i][1];
  var h = 0; for (var j = 0; j < n.length; j++) h = (h * 31 + n.charCodeAt(j)) | 0;
  return PAL8[Math.abs(h) % PAL8.length];
}
function S() { return D.settings; }
function bell(i) { return (D.bells && D.bells[i]) || null; }
function fillTimes(list) {
  return (list || []).map(function (l, i) {
    var b = bell(i) || {};
    return { id: l.id || uid(), name: l.name || '', room: l.room || '', start: l.start || b.start || '', end: l.end || b.end || '' };
  });
}
function lessonsOn(date) {
  var iso = localISO(date), ovr = D.overrides && D.overrides[iso];
  var raw = ovr || (D.schedule[String(isoDay(date))] || []);
  return { list: fillTimes(raw), ovr: !!ovr };
}
function stateOf(list) {
  var now = nowMin(), cur = -1, next = -1;
  list.forEach(function (l, i) {
    var s = hm(l.start), e = hm(l.end);
    if (s >= 0 && e >= 0 && now >= s && now < e && cur < 0) cur = i;
    if (s >= 0 && s > now && next < 0) next = i;
  });
  return { cur: cur, next: next };
}
function subLine(l, times, rooms) {
  var p = [];
  if (times && l.start) p.push(l.start + (l.end ? ' – ' + l.end : ''));
  if (rooms && l.room) p.push(/^\d/.test(l.room) ? 'каб. ' + l.room : l.room);
  return p.join(' · ');
}
function curList() { return UI.ovrEdit ? (D.overrides[UI.ovrEdit] = D.overrides[UI.ovrEdit] || []) : (D.schedule[String(UI.day)] = D.schedule[String(UI.day)] || []); }
function save() {
  try {
    var j = JSON.stringify(D);
    if (A) A.saveData(j); else localStorage.setItem('rasp_data', j);
  } catch (e) {}
}
var saveSoon = throttle(save, 400);
function snapshot(label) { undoSnap = JSON.stringify(D); undoLabel = label || 'Вернуть'; }
function doUndo() {
  if (!undoSnap) return;
  try { D = JSON.parse(undoSnap); } catch (e) { return; }
  undoSnap = null; save(); render(); toast('ok', 'Отменено');
}
function normalize(d) {
  d = d || {};
  d.version = 1;
  d.schedule = d.schedule || {};
  for (var i = 1; i <= 7; i++) d.schedule[String(i)] = d.schedule[String(i)] || [];
  d.bells = d.bells && d.bells.length ? d.bells : JSON.parse(JSON.stringify(DEF_BELLS));
  d.overrides = d.overrides || {};
  d.settings = Object.assign({}, DEF_SET, d.settings || {});
  d.meta = d.meta || {};
  return d;
}
function boot() {
  var data = null;
  if (A) { try { data = JSON.parse(A.getData()); } catch (e) {} }
  else {
    try { data = JSON.parse(localStorage.getItem('rasp_data')); } catch (e) {}
    if (!data) {
      fetch('seed.json').then(function (r) { return r.json(); }).then(function (j) { D = normalize(j); afterBoot(); }).catch(function () { D = normalize({}); afterBoot(); });
      return;
    }
  }
  D = normalize(data); afterBoot();
}
function afterBoot() {
  applyBars();
  render();
  if (A) { var p = A.consumePending(); if (p) { try { window.__importResult(JSON.parse(p)); } catch (e) {} } }
  setInterval(tick, 30000);
  document.addEventListener('visibilitychange', function () { if (!document.hidden) tick(); });
}
function tick() {
  setTopDate();
  if (UI.tab === 'today') render();
  else if (UI.tab === 'widget') renderPreview();
}
function applyBars() {
  if (!A) return;
  try { A.setBars('#0B0F1E', false); } catch (e) {}
}
function setTopDate() {
  var d = new Date();
  $('#topDate').textContent = DSHORT[isoDay(d)].toLowerCase() + ', ' + ruLong(d);
}
var NAV = [['today','Сегодня','today'],['week','Неделя','week'],['import','Импорт','imp'],['widget','Виджет','wid']];
function render() {
  var v = $('#view');
  UI.scroll[UI.tab] = UI.scroll[UI.tab] || 0;
  setTopDate();
  $('#logoBox').innerHTML = ic('logo');
  $('#pinTop').innerHTML = ic('pin');
  $('#nav').innerHTML = NAV.map(function (n) {
    return '<button data-act="tab" data-tab="' + n[0] + '" class="' + (UI.tab === n[0] ? 'on' : '') + '">' + ic(n[2]) + '<span>' + n[1] + '</span>' + (n[0] === 'import' && UI.review ? '<i class="dot"></i>' : '') + '</button>';
  }).join('');
  if (UI.tab === 'today') v.innerHTML = viewToday();
  else if (UI.tab === 'week') v.innerHTML = viewWeek();
  else if (UI.tab === 'import') v.innerHTML = viewImport();
  else v.innerHTML = viewWidget();
  if (UI.tab === 'widget') renderPreview();
  v.scrollTop = UI.scroll[UI.tab] || 0;
}
document.addEventListener('scroll', function (e) {
  if (e.target && e.target.id === 'view') UI.scroll[UI.tab] = e.target.scrollTop;
}, true);
function viewToday() {
  var d = new Date(), t = lessonsOn(d), st = stateOf(t.list), h = '';
  var dn = DAYS[isoDay(d)];
  if (!D.meta.onboarded) {
    h += '<div class="card coach" style="--d:.02s"><h2 class="sec" style="margin-top:0">Быстрый старт</h2>' +
      '<div class="step"><i>1</i><div><b>Проверь расписание.</b> Я заполнил пример — замени его своим во вкладке «Неделя» или отправь файл/фото во вкладке «Импорт».</div></div>' +
      '<div class="step"><i>2</i><div><b>Настрой виджет</b> во вкладке «Виджет»: цвета, градиент, скругление, прозрачность, шрифт.</div></div>' +
      '<div class="step"><i>3</i><div><b>Добавь на рабочий стол</b> и растяни за края — виджет подстроится.</div></div>' +
      '<div class="rowbtns mt12"><button class="btn pri grow" data-act="pin">' + ic('pin') + 'Добавить виджет</button><button class="btn ghost" data-act="coach-ok">Понятно</button></div></div>';
  }
  if (t.ovr) {
    h += '<div class="banner" style="--d:.04s">' + ic('warn') + '<div class="bt"><b>Особый день.</b> Сегодня действует изменённое расписание только на эту дату.</div>' +
      '<button class="btn sm" data-act="ovr-open" data-date="' + todayISO() + '">Открыть</button></div>';
  }
  var cur = st.cur >= 0 ? t.list[st.cur] : null, nxt = st.next >= 0 ? t.list[st.next] : null;
  h += '<div class="card hero" style="--d:.06s">';
  if (cur) {
    var e = hm(cur.end), s0 = hm(cur.start), left = Math.max(0, e - nowMin());
    var pct = e > s0 ? clamp(((nowMin() - s0) / (e - s0)) * 100, 0, 100) : 0;
    h += '<div class="k">Идёт урок · ' + esc(dn) + '</div><div class="nm">' + esc(cur.name) + '</div>' +
      '<div class="tm">до <b>' + esc(cur.end) + '</b> · осталось <b>' + left + ' мин</b>' + (cur.room ? ' · ' + esc(/^\d/.test(cur.room) ? 'каб. ' + cur.room : cur.room) : '') + '</div>' +
      '<div class="pbar"><i style="width:' + pct.toFixed(1) + '%"></i></div>';
  } else if (nxt) {
    var s1 = hm(nxt.start), delta = Math.max(0, s1 - nowMin());
    h += '<div class="k">Следующий урок · ' + esc(dn) + '</div><div class="nm">' + esc(nxt.name) + '</div>' +
      '<div class="tm">в <b>' + esc(nxt.start) + '</b> · через <b>' + delta + ' мин</b>' + (nxt.room ? ' · ' + esc(/^\d/.test(nxt.room) ? 'каб. ' + nxt.room : nxt.room) : '') + '</div>';
  } else {
    h += '<div class="k">' + esc(dn) + ', ' + ruLong(d) + '</div><div class="nm">' + (t.list.length ? 'Уроки закончены ✓' : 'Свободный день ✨') + '</div>' +
      '<div class="tm">' + (t.list.length ? 'Можно отдыхать и делать домашку спокойно.' : 'Уроков нет — отличный повод выспаться.') + '</div>';
  }
  var last = t.list.length ? t.list[t.list.length - 1].end : '';
  h += '<div class="chips"><span class="chip">' + t.list.length + ' ' + plural(t.list.length, 'урок', 'урока', 'уроков') + '</span>' +
    (last ? '<span class="chip">до ' + esc(last) + '</span>' : '') +
    (t.ovr ? '<span class="chip hot">изменён на сегодня</span>' : '') + '</div></div>';
  h += '<div class="card" style="--d:.1s"><div class="wstrip">' + [1,2,3,4,5,6,7].map(function (i) {
    var cnt = (D.schedule[String(i)] || []).length;
    var isT = i === isoDay(d);
    return '<button data-act="open-day" data-day="' + i + '" class="' + (isT ? 'today' : '') + '"><span class="n">' + cnt + (hasOvrDay(i) ? '<i></i>' : '') + '</span>' + DSHORT[i] + '</button>';
  }).join('') + '</div></div>';
  h += '<h2 class="sec">Лента дня</h2>';
  if (!t.list.length) {
    h += '<div class="card empty" style="--d:.14s">' + ic('sun', 74) + '<b>Пусто и прекрасно</b>Добавь уроки вручную или отправь фото расписания.<div class="rowbtns mt12" style="justify-content:center"><button class="btn sm" data-act="tab" data-tab="import">' + ic('imp') + 'Импорт</button><button class="btn sm" data-act="tab" data-tab="week">' + ic('plus') + 'Вручную</button></div></div>';
  } else {
    h += '<div class="card tl" style="--d:.14s">';
    var now = nowMin(), placed = false;
    t.list.forEach(function (l, i) {
      var s0 = hm(l.start);
      if (!placed && st.cur < 0 && s0 >= 0 && s0 > now) {
        h += '<div class="nowline"><i></i>' + mh(now) + '</div>'; placed = true;
      }
      var cls = i === st.cur ? 'cur' : ((st.cur >= 0 && i < st.cur) || (st.cur < 0 && st.next >= 0 && i < st.next) ? 'past' : '');
      var col = subjectColor(l.name);
      h += '<div class="lrow ' + cls + '" style="--c:' + col + '"><div class="lt">' + (l.start || '—') + '<small>' + (l.end || '') + '</small></div>' +
        '<div class="ld"><i></i>' + (i < t.list.length - 1 ? '<u></u>' : '') + '</div>' +
        '<div class="li"><b>' + (i + 1) + '. ' + esc(l.name) + '</b><span>' + esc(l.room ? (/^\d/.test(l.room) ? 'каб. ' + l.room : l.room) : '') + '</span></div>' +
        (i === st.cur ? '<span class="st now">ИДЁТ</span>' : i === st.next ? '<span class="st next">ДАЛЬШЕ</span>' : '') + '</div>';
    });
    h += '</div>';
  }
  h += '<div class="rowbtns mt8"><button class="btn sm grow" data-act="ovr-today">' + ic('edit') + 'Изменить только сегодня</button>' +
    '<button class="btn sm" data-act="tab" data-tab="week">' + ic('week') + 'Вся неделя</button></div>';
  h += '<div class="foot">Расписание · офлайн · данные только на твоём телефоне</div>';
  return h;
}
function plural(n, a, b, c) { var m = n % 100; if (m >= 11 && m <= 14) return c; m = n % 10; return m === 1 ? a : (m >= 2 && m <= 4 ? b : c); }
function hasOvrDay(i) {
  var keys = Object.keys(D.overrides || {});
  for (var k = 0; k < keys.length; k++) if (isoDay(parseISO(keys[k])) === i) return true;
  return false;
}
function viewWeek() {
  var h = '';
  if (UI.ovrEdit) {
    var dd = parseISO(UI.ovrEdit);
    h += '<div class="banner">' + ic('warn') + '<div class="bt"><b>Особый день: ' + shortD(UI.ovrEdit) + ' · ' + DAYS[isoDay(dd)] + '.</b> Правки применяются только к этой дате, обычная неделя не меняется.</div>' +
      '<button class="btn sm" data-act="ovr-exit">' + ic('back') + 'Неделя</button></div>';
  } else {
    h += '<div class="search">' + ic('search') + '<input id="wsearch" data-inp="search" placeholder="Найти урок по всей неделе…" value="' + esc(UI.search) + '"></div>';
    h += '<div class="dtabs">' + [1,2,3,4,5,6,7].map(function (i) {
      return '<button data-act="day" data-day="' + i + '" class="' + (UI.day === i ? 'on' : '') + (i === isoDay(new Date()) ? ' today' : '') + '">' + DSHORT[i] + '</button>';
    }).join('') + '</div>';
  }
  h += '<div id="weekBody">' + weekBody() + '</div>';
  if (!UI.ovrEdit) h += overridesBlock() + bellsBlock();
  else h += '<div class="rowbtns mt8"><button class="btn warn grow" data-act="ovr-del" data-date="' + UI.ovrEdit + '">' + ic('trash') + 'Убрать особый день</button></div>';
  return h;
}
function weekBody() {
  var q = UI.search.trim().toLowerCase();
  if (q && !UI.ovrEdit) {
    var hits = [];
    [1,2,3,4,5,6,7].forEach(function (i) {
      (D.schedule[String(i)] || []).forEach(function (l, idx) {
        if ((l.name || '').toLowerCase().indexOf(q) >= 0 || (l.room || '').toLowerCase().indexOf(q) >= 0) hits.push({ day: i, l: l, idx: idx });
      });
    });
    if (!hits.length) return '<div class="card empty">' + ic('search', 60) + '<b>Ничего не нашлось</b>Попробуй короче: «физ», «214», «англ».</div>';
    return '<div class="card"><h2 class="sec" style="margin-top:0">Найдено: ' + hits.length + '</h2>' + hits.map(function (x) {
      var fl = fillTimes([x.l])[0];
      return '<button class="lhead" data-act="hit" data-day="' + x.day + '" data-id="' + esc(x.l.id) + '" style="width:100%"><span class="no" style="--c:' + subjectColor(x.l.name) + ';background:' + subjectColor(x.l.name) + '">' + (x.idx + 1) + '</span><span class="tx"><b>' + esc(x.l.name) + '</b><span>' + esc(subLine(fl, true, true)) + '</span></span><span class="srch-hit">' + DSHORT[x.day] + '</span></button>';
    }).join('') + '</div>';
  }
  var list = curList();
  var fl = fillTimes(list);
  var h = '<div class="flex mb8"><h2 class="sec grow" style="margin:0">' + (UI.ovrEdit ? shortD(UI.ovrEdit) + ' · особый день' : DAYS[UI.day]) + ' · ' + list.length + '</h2>' +
    (!UI.ovrEdit && UI.copyDay && UI.copyDay !== UI.day ? '<button class="btn sm" data-act="paste-day">' + ic('copy') + 'Вставить ' + DSHORT[UI.copyDay] + '</button>' : '') + '</div>';
  if (!list.length) h += '<div class="card empty">' + ic('cal', 60) + '<b>Пока пусто</b>' + (UI.day >= 6 && !UI.ovrEdit ? 'Выходной — так и задумано. Но можно добавить.' : 'Добавь первый урок кнопкой ниже.') + '</div>';
  list.forEach(function (l, i) { h += lessonCard(l, fl[i], i, list.length); });
  h += '<div class="rowbtns mt8"><button class="btn pri grow" data-act="add">' + ic('plus') + 'Добавить урок</button></div>';
  h += '<div class="rowbtns mt8">' +
    '<button class="btn sm grow" data-act="bells-fill">' + ic('clock') + 'Время по звонкам</button>' +
    '<button class="btn sm" data-act="copy-day">' + ic('copy') + 'Копировать</button>' +
    '<button class="btn sm warn" data-act="clear-day">' + ic('trash') + 'Очистить</button></div>';
  return h;
}
function lessonCard(l, fl, i, n) {
  var col = l.color || subjectColor(l.name);
  var open = UI.expanded === l.id;
  var sum = subLine(fl, true, true) || 'время по звонкам';
  return '<div class="lcard' + (open ? ' open' : '') + '" data-card="' + esc(l.id) + '" style="--d:' + (i * 0.03) + 's">' +
    '<button class="lhead" data-act="expand" data-id="' + esc(l.id) + '"><span class="no" style="background:' + col + '">' + (i + 1) + '</span>' +
    '<span class="tx"><b class="lname">' + esc(l.name || 'Новый урок') + '</b><span class="lsum">' + esc(sum) + '</span></span>' +
    '<span class="chev">' + ic('chev', 18) + '</span></button>' +
    '<div class="lbody"><div class="fgrid">' +
    '<div class="fld wide"><label>Предмет</label><input data-inp="les" data-id="' + esc(l.id) + '" data-f="name" value="' + esc(l.name) + '" placeholder="Например, Алгебра"></div>' +
    '<div class="fld"><label>Кабинет</label><input data-inp="les" data-id="' + esc(l.id) + '" data-f="room" value="' + esc(l.room) + '" placeholder="214"></div>' +
    '<div class="fld"><label>№ / цвет</label><div class="flex"><button class="mini color" style="--c:' + col + ';background:' + col + '" data-act="cycle-color" data-id="' + esc(l.id) + '" aria-label="Цвет"></button><span class="kbd">нажми — сменит цвет</span></div></div>' +
    '<div class="fld"><label>Начало</label><input type="time" data-inp="les" data-id="' + esc(l.id) + '" data-f="start" value="' + esc(l.start || '') + '"></div>' +
    '<div class="fld"><label>Конец</label><input type="time" data-inp="les" data-id="' + esc(l.id) + '" data-f="end" value="' + esc(l.end || '') + '"></div>' +
    '</div><div class="lact">' +
    '<button class="mini" data-act="move" data-id="' + esc(l.id) + '" data-dir="-1"' + (i === 0 ? ' disabled' : '') + '>' + ic('up') + '</button>' +
    '<button class="mini" data-act="move" data-id="' + esc(l.id) + '" data-dir="1"' + (i === n - 1 ? ' disabled' : '') + '>' + ic('down') + '</button>' +
    '<span class="sp"></span><span class="kbd">пустое время = звонок №' + (i + 1) + '</span><span class="sp"></span>' +
    '<button class="mini danger" data-act="del" data-id="' + esc(l.id) + '">' + ic('trash') + '</button>' +
    '</div></div></div>';
}
function overridesBlock() {
  var keys = Object.keys(D.overrides || {}).sort();
  var h = '<h2 class="sec">Особые даты</h2><div class="card">';
  if (!keys.length) h += '<p style="font-size:12.5px;color:var(--mut);margin-bottom:10px">Здесь живут изменения «только на один день»: замена расписания на конкретную дату, контрольные, сокращённые дни. Обычная неделя при этом не трогается.</p>';
  else h += '<div class="mb8">' + keys.map(function (k) {
    var d = parseISO(k), n = (D.overrides[k] || []).length;
    return '<button class="ovrchip' + (k === todayISO() ? ' today' : '') + '" data-act="ovr-open" data-date="' + k + '">' + ic('cal', 14) + shortD(k) + ' · ' + DSHORT[isoDay(d)] + ' <small>' + n + ' ' + plural(n, 'урок', 'урока', 'уроков') + '</small></button>';
  }).join('') + '</div>';
  h += '<div class="flex"><div class="fld grow"><label>Новая особая дата</label><input type="date" id="ovrDate" value="' + todayISO() + '"></div>' +
    '<button class="btn sm pri" data-act="ovr-new" style="margin-top:16px">' + ic('plus') + 'Создать</button></div>' +
    '<p class="kbd mt8">Создам копию обычного дня этой даты — дальше правь как нужно.</p></div>';
  return h;
}
function bellsBlock() {
  var h = '<h2 class="sec">Звонки по умолчанию</h2><div class="card"><p style="font-size:12px;color:var(--mut);margin-bottom:8px">Если у урока не указано своё время — берётся звонок с тем же номером.</p>';
  D.bells.forEach(function (b, i) {
    h += '<div class="rrow" style="grid-template-columns:26px 1fr 1fr"><span class="kbd" style="font-weight:800">' + (i + 1) + '</span>' +
      '<input type="time" data-inp="bell" data-i="' + i + '" data-f="start" value="' + esc(b.start) + '">' +
      '<input type="time" data-inp="bell" data-i="' + i + '" data-f="end" value="' + esc(b.end) + '"></div>';
  });
  h += '<div class="rowbtns mt8"><button class="btn sm grow" data-act="bell-add">' + ic('plus') + 'Звонок</button><button class="btn sm warn" data-act="bell-del">' + ic('trash') + 'Убрать последний</button></div></div>';
  return h;
}
function viewImport() {
  if (UI.review) return reviewView();
  var h = '<h2 class="sec" style="margin-top:0">Откуда берём расписание</h2><div class="srcgrid">' +
    '<button class="src f" data-act="imp-file" style="--d:.02s">' + ic('file') + '<b>Файл</b><span>PDF или XLSX — таблица школы, экспорт из дневника</span></button>' +
    '<button class="src p" data-act="imp-image" style="--d:.06s">' + ic('image') + '<b>Фото</b><span>Сфоткай стенд или скрин — распознаю текст на русском</span></button>' +
    '<button class="src t" data-act="imp-manual" style="--d:.1s">' + ic('text') + '<b>Текстом</b><span>Вставь расписание сообщением — разберу по дням</span></button>' +
    '<button class="src b" data-act="imp-file" style="--d:.14s">' + ic('undo') + '<b>Резервная копия</b><span>JSON-копия приложения — восстановит всё как было</span></button></div>';
  h += '<div class="hint mt12">' + ic('spark', 15) + ' Можно проще: в галерее или файловом менеджере нажми <b>«Поделиться» → «Расписание»</b> — файл сам прилетит сюда на проверку.</div>';
  if (UI.manualOpen) {
    h += '<h2 class="sec">Текст расписания</h2><textarea class="manual" data-inp="manual" placeholder="Понедельник&#10;1. Алгебра 8:30-9:15 каб. 214&#10;2. Русский язык каб. 305&#10;Вторник&#10;1. Физика 9:25-10:10 каб. 301…">' + esc(UI.manual) + '</textarea>' +
      '<div class="rowbtns mt8"><button class="btn pri grow" data-act="imp-parse">' + ic('spark') + 'Разобрать текст</button></div>';
  }
  h += '<h2 class="sec">Как это работает</h2><div class="card"><div class="coach">' +
    '<div class="step"><i>1</i><div><b>Распознавание.</b> PDF читаю напрямую (или OCR для сканов), XLSX — как таблицу, фото — офлайн-OCR rus+eng. Интернет не нужен.</div></div>' +
    '<div class="step"><i>2</i><div><b>Проверка.</b> Покажу, что понял: дни, уроки, время, кабинеты. Всё можно поправить перед применением.</div></div>' +
    '<div class="step"><i>3</i><div><b>Применение.</b> Обновить всю неделю, только один день недели или <b>одну конкретную дату</b> — остальное не тронется.</div></div>' +
    '</div></div><div class="foot">Файлы не покидают телефон · до 30 МБ · PDF до 6 страниц</div>';
  return h;
}
function reviewView() {
  var r = UI.review;
  var total = r.groups.reduce(function (a, g) { return a + g.rows.length; }, 0);
  var h = '<div class="banner" style="border-color:rgba(34,211,238,.4);background:linear-gradient(90deg,rgba(34,211,238,.12),transparent)">' + ic('check') +
    '<div class="bt"><b>Проверь результат.</b> ' + esc(r.name || 'Источник') + (r.engine ? ' · ' + esc(r.engine) : '') + ' · найдено ' + total + ' ' + plural(total, 'урок', 'урока', 'уроков') + '. Нажми на любое поле, чтобы поправить.</div>' +
    '<button class="mini" data-act="rev-close">' + ic('close') + '</button></div>';
  h += '<h2 class="sec" style="margin-top:6px">Куда применить</h2><div class="modes">' +
    modeBtn('week', 'Обновить неделю', 'Заменю только те дни, что нашёл в источнике. Остальные дни останутся.') +
    modeBtn('day', 'Один день недели', 'Всё распознанное — в выбранный день обычной недели.') +
    modeBtn('date', 'Одна конкретная дата', 'Особый день: изменение только на выбранную дату, неделя не меняется.') + '</div>';
  if (r.mode === 'day') h += '<div class="fld mt8"><label>День недели</label><select data-inp="rev-day">' + dayOpts(r.day) + '</select></div>';
  if (r.mode === 'date') h += '<div class="fld mt8"><label>Дата</label><input type="date" data-inp="rev-date" value="' + esc(r.date) + '"></div>';
  h += '<h2 class="sec">Что распознано</h2><div id="revBody">' + revBody() + '</div>';
  h += '<div class="rowbtns mt8"><button class="btn sm ghost grow" data-act="rev-raw">' + ic('text') + (r.showRaw ? 'Скрыть исходный текст' : 'Исходный текст') + '</button></div>';
  if (r.showRaw) h += '<pre class="raw mt8">' + esc(r.raw || '(пусто)') + '</pre>';
  h += '<div class="rowbtns mt12"><button class="btn pri grow" data-act="rev-apply">' + ic('check') + 'Применить расписание</button>' +
    '<button class="btn ghost" data-act="rev-close">Отмена</button></div>';
  return h;
}
function modeBtn(id, t, s) {
  return '<button class="mode' + (UI.review.mode === id ? ' on' : '') + '" data-act="rev-mode" data-mode="' + id + '"><span class="rd"></span><span><b>' + t + '</b><span>' + s + '</span></span></button>';
}
function dayOpts(sel) {
  return [1,2,3,4,5,6,7].map(function (i) { return '<option value="' + i + '"' + (i === sel ? ' selected' : '') + '>' + DAYS[i] + '</option>'; }).join('');
}
function revBody() {
  var r = UI.review;
  if (!r.groups.length || !r.groups.some(function (g) { return g.rows.length; })) {
    return '<div class="card empty">' + ic('warn', 60) + '<b>Не удалось разобрать автоматически</b>Посмотри исходный текст ниже — или добавь уроки вручную, это быстро.<div class="rowbtns mt12" style="justify-content:center"><button class="btn sm" data-act="rev-manual">' + ic('plus') + 'В редактор</button></div></div>';
  }
  return r.groups.map(function (g, gi) {
    return '<div class="rgrp"><div class="gh">' + ic('cal', 16) + '<select data-inp="rev-gday" data-g="' + gi + '">' + dayOpts(g.day) + '</select><small>' + g.rows.length + ' ' + plural(g.rows.length, 'урок', 'урока', 'уроков') + '</small>' +
      '<button class="mini danger" data-act="rev-gdel" data-g="' + gi + '">' + ic('trash') + '</button></div>' +
      g.rows.map(function (row, ri) {
        return '<div class="rrow"><input data-inp="rev" data-g="' + gi + '" data-r="' + ri + '" data-f="name" value="' + esc(row.name) + '" placeholder="Предмет">' +
          '<input type="time" data-inp="rev" data-g="' + gi + '" data-r="' + ri + '" data-f="start" value="' + esc(row.start) + '">' +
          '<input type="time" data-inp="rev" data-g="' + gi + '" data-r="' + ri + '" data-f="end" value="' + esc(row.end) + '">' +
          '<input data-inp="rev" data-g="' + gi + '" data-r="' + ri + '" data-f="room" value="' + esc(row.room) + '" placeholder="каб.">' +
          '<button class="mini danger" data-act="rev-del" data-g="' + gi + '" data-r="' + ri + '">' + ic('close', 13) + '</button></div>';
      }).join('') +
      '<div style="padding:7px 10px"><button class="btn sm ghost" data-act="rev-add" data-g="' + gi + '">' + ic('plus', 14) + 'Урок</button></div></div>';
  }).join('');
}
var DAYRX = [
  [/понедель|(^|[\s(])пн([\s).,]|$)/i, 1], [/вторник|(^|[\s(])вт([\s).,]|$)/i, 2],
  [/сред[аы]|(^|[\s(])ср([\s).,]|$)/i, 3], [/четверг|(^|[\s(])чт([\s).,]|$)/i, 4],
  [/пятниц|(^|[\s(])пт([\s).,]|$)/i, 5], [/суббот|(^|[\s(])сб([\s).,]|$)/i, 6],
  [/воскрес|(^|[\s(])вс([\s).,]|$)/i, 7],
  [/monday|(^|\s)mon(\s|$)/i, 1], [/tuesday|(^|\s)tue(\s|$)/i, 2], [/wednesday|(^|\s)wed(\s|$)/i, 3],
  [/thursday|(^|\s)thu(\s|$)/i, 4], [/friday|(^|\s)fri(\s|$)/i, 5], [/saturday|(^|\s)sat(\s|$)/i, 6], [/sunday|(^|\s)sun(\s|$)/i, 7]
];
var RX_RANGE = /(\d{1,2})[:.](\d{2})\s*[-–—~]\s*(\d{1,2})[:.](\d{2})/;
var RX_ONE = /(?:^|\s)(\d{1,2})[:.](\d{2})(?!\d)/;
var RX_ROOM = /(?:каб(?:инет)?\.?\s*№?\s*|ауд\.?\s*|к\.\s*)(\d{1,4}\s*[а-яa-zё]?)/i;
var RX_NUM = /^\s*(\d{1,2})\s*[.)\-–—:]?\s+/;
var RX_JUNK = /^(обед|перемена|завтрак|полдник|уроки?|время|каб\.?|№|день|неделя|расписание.*|класс.*|утверждаю.*|директор.*|\d+|[-–—•|.]+)$/i;
function findDay(s) {
  var t = String(s || '').trim().toLowerCase().replace(/ё/g, 'е');
  for (var i = 0; i < DAYRX.length; i++) if (DAYRX[i][0].test(t)) return DAYRX[i][1];
  return 0;
}
function cleanLesson(raw) {
  var s = String(raw || '').replace(/\s+/g, ' ').trim();
  if (!s || RX_JUNK.test(s)) return null;
  var start = '', end = '', room = '';
  var m = s.match(RX_RANGE);
  if (m) { start = pad(+m[1]) + ':' + m[2]; end = pad(+m[3]) + ':' + m[4]; s = s.replace(RX_RANGE, ' '); }
  else { m = s.match(RX_ONE); if (m) { start = pad(+m[1]) + ':' + m[2]; s = s.replace(RX_ONE, ' '); } }
  m = s.match(RX_ROOM);
  if (m) { room = m[1].trim(); s = s.replace(RX_ROOM, ' '); }
  s = s.replace(RX_NUM, '').replace(/^[-–—:.,\s]+|[-–—:.,\s]+$/g, '').replace(/\s{2,}/g, ' ').trim();
  if (s.length < 2 || !/[а-яa-zё]/i.test(s)) return null;
  return { id: uid(), name: s, room: room, start: start, end: end };
}
function parseText(text) {
  var lines = String(text || '').split(/\r?\n/);
  var groups = [], cur = null;
  lines.forEach(function (line) {
    var t = line.trim();
    if (!t) return;
    var d = findDay(t);
    if (d && t.length < 48 && !/^\d/.test(t)) { cur = { day: d, rows: [] }; groups.push(cur); return; }
    if (/расписан|утвержд|класс\s*\d|^\d{1,2}[./]\d{1,2}/i.test(t) && t.length < 40 && !RX_RANGE.test(t)) return;
    var l = cleanLesson(t);
    if (l) { if (!cur) { cur = { day: 0, rows: [] }; groups.push(cur); } cur.rows.push(l); }
  });
  return groups.filter(function (g) { return g.rows.length; });
}
function cellTime(v) {
  var s = String(v || '').trim();
  if (/^0[.,]\d+$/.test(s)) {
    var mins = Math.round(parseFloat(s.replace(',', '.')) * 1440);
    return mh(clamp(mins, 0, 1439));
  }
  return s;
}
function parseTable(rows) {
  var norm = rows.map(function (r) { return r.map(function (c) { return cellTime(c); }); })
    .filter(function (r) { return r.some(function (c) { return String(c).trim(); }); });
  if (!norm.length) return [];
  var headerIdx = -1, dayCols = {};
  for (var i = 0; i < Math.min(norm.length, 4); i++) {
    var found = {}, cnt = 0;
    norm[i].forEach(function (c, ci) { var d = findDay(c); if (d && String(c).trim().length < 24) { found[ci] = d; cnt++; } });
    if (cnt >= 2) { headerIdx = i; dayCols = found; break; }
  }
  var groups = [];
  if (headerIdx >= 0) {
    var byDay = {};
    Object.keys(dayCols).forEach(function (ci) { byDay[dayCols[ci]] = { day: dayCols[ci], rows: [] }; });
    var timeCol = -1, endCol = -1;
    norm[headerIdx].forEach(function (c, ci) {
      if (dayCols[ci] !== undefined) return;
      if (/врем|начал/i.test(c) && timeCol < 0) timeCol = ci;
      else if (/конец|оконч/i.test(c) && endCol < 0) endCol = ci;
    });
    if (timeCol < 0) {
      for (var ci2 = 0; ci2 < norm[headerIdx].length; ci2++) {
        if (dayCols[ci2] !== undefined) continue;
        var tvals = norm.slice(headerIdx + 1).map(function (r) { return String(r[ci2] || ''); });
        if (tvals.length && tvals.filter(function (v) { return RX_ONE.test(v) || RX_RANGE.test(v); }).length >= tvals.length * 0.5) { timeCol = ci2; break; }
      }
    }
    for (var ri = headerIdx + 1; ri < norm.length; ri++) {
      var row = norm[ri];
      var tStart = '', tEnd = '';
      if (timeCol >= 0) {
        var tv = String(row[timeCol] || '');
        var mm = tv.match(RX_RANGE);
        if (mm) { tStart = pad(+mm[1]) + ':' + mm[2]; tEnd = pad(+mm[3]) + ':' + mm[4]; }
        else { var mo = tv.match(RX_ONE); if (mo) tStart = pad(+mo[1]) + ':' + mo[2]; }
      }
      if (endCol >= 0) { var me = String(row[endCol] || '').match(RX_ONE); if (me) tEnd = pad(+me[1]) + ':' + me[2]; }
      Object.keys(dayCols).forEach(function (cix) {
        var cell = String(row[cix] || '').replace(/\n/g, ' / ').trim();
        if (!cell) return;
        var l = cleanLesson(cell);
        if (l) { if (!l.start && tStart) l.start = tStart; if (!l.end && tEnd) l.end = tEnd; byDay[dayCols[cix]].rows.push(l); }
      });
    }
    Object.keys(byDay).sort(function (a, b) { return byDay[a].day - byDay[b].day; }).forEach(function (k) {
      if (byDay[k].rows.length) groups.push(byDay[k]);
    });
    return groups;
  }
  var single = { day: 0, rows: [] };
  var w = Math.max.apply(null, norm.map(function (r) { return r.length; }));
  var nameCol = 0, best = -1, tCol = -1, rCol = -1;
  for (var c = 0; c < w; c++) {
    var vals = norm.map(function (r) { return String(r[c] || '').trim(); }).filter(Boolean);
    if (!vals.length) continue;
    var letters = vals.filter(function (v) { return /[а-яa-zё]{3,}/i.test(v) && !RX_ROOM.test(v); }).length;
    var times = vals.filter(function (v) { return RX_ONE.test(v) || RX_RANGE.test(v); }).length;
    var rooms = vals.filter(function (v) { return RX_ROOM.test(v) || /^\d{1,4}[а-яa-z]?$/i.test(v); }).length;
    if (times >= vals.length * 0.5 && tCol < 0) tCol = c;
    else if (rooms >= vals.length * 0.6 && rCol < 0 && c !== tCol) rCol = c;
    if (letters > best) { best = letters; nameCol = c; }
  }
  norm.forEach(function (r) {
    var name = String(r[nameCol] || '').replace(/\n/g, ' / ');
    var l = cleanLesson(name);
    if (!l) return;
    if (tCol >= 0 && tCol !== nameCol) {
      var tv2 = String(r[tCol] || '');
      var m2 = tv2.match(RX_RANGE);
      if (m2) { l.start = pad(+m2[1]) + ':' + m2[2]; l.end = pad(+m2[3]) + ':' + m2[4]; }
      else { var m3 = tv2.match(RX_ONE); if (m3) l.start = pad(+m3[1]) + ':' + m3[2]; }
    }
    if (rCol >= 0 && rCol !== nameCol && !l.room) l.room = String(r[rCol] || '').replace(/^каб\.?\s*/i, '').trim();
    single.rows.push(l);
  });
  if (single.rows.length) groups.push(single);
  return groups;
}
function rowsToText(rows) { return rows.map(function (r) { return r.join(' | '); }).join('\n'); }
function buildReview(r) {
  var groups = [], raw = '';
  if (r.kind === 'table') { groups = parseTable(r.rows || []); raw = rowsToText(r.rows || []); }
  else { groups = parseText(r.text || ''); raw = r.text || ''; }
  var hasDays = groups.some(function (g) { return g.day; });
  groups.forEach(function (g) { if (!g.day) g.day = UI.day || isoDay(new Date()); });
  UI.review = {
    groups: groups, raw: raw, name: r.name || 'Текст', engine: r.engine || '',
    mode: hasDays && groups.length > 1 ? 'week' : 'day',
    day: isoDay(new Date()), date: todayISO(), showRaw: groups.length === 0
  };
  UI.tab = 'import';
  render();
  hap(18);
  toast('info', groups.length ? 'Распознал ' + groups.reduce(function (a, g) { return a + g.rows.length; }, 0) + ' ' + plural(groups.reduce(function (a, g) { return a + g.rows.length; }, 0), 'урок', 'урока', 'уроков') + ' — проверь и примени' : 'Текст прочитан, но структура неясна — посмотри исходник');
}
window.__importProgress = function (pct, stage) {
  var sc = $('#scan');
  if (sc.classList.contains('hidden')) {
    sc.classList.remove('hidden');
    sc.innerHTML = '<div class="scard"><div class="docscan"><i></i><i></i><i></i><i></i></div><b>Распознаю расписание</b><span id="scanStage"></span><div class="spct" id="scanPct">0%</div><div class="sbar"><i id="scanBar" style="width:0%"></i></div><button class="btn sm ghost" data-act="imp-cancel">Отмена</button></div>';
  }
  $('#scanStage').textContent = stage || '';
  $('#scanPct').textContent = Math.round(pct) + '%';
  $('#scanBar').style.width = clamp(pct, 0, 100) + '%';
};
window.__importResult = function (r) {
  $('#scan').classList.add('hidden');
  if (!D) { setTimeout(function () { window.__importResult(r); }, 400); return; }
  if (!r || r.error) { toast('err', (r && r.error) || 'Не получилось прочитать файл'); UI.tab = 'import'; render(); return; }
  if (r.kind === 'backup') {
    var data = null;
    try { data = JSON.parse(r.text); } catch (e) {}
    if (!data || !data.schedule) { toast('err', 'Это не резервная копия Расписания'); return; }
    modal('Восстановить копию?', 'Все текущие уроки, особые даты и настройки виджета будут заменены данными из копии. Действие можно отменить сразу после.', 'Восстановить', function () {
      snapshot(); D = normalize(data); save(); UI.tab = 'today'; UI.ovrEdit = null; render();
      toast('ok', 'Копия восстановлена', { label: 'Отмена', fn: doUndo });
    });
    UI.tab = 'import'; render();
    return;
  }
  buildReview(r);
};
function viewWidget() {
  var s = S();
  var h = '<div class="wprevWrap"><div class="wall w' + UI.wall + '" data-act="wall"><span class="walltag">обои · нажми</span><div id="wprev"></div></div></div>';
  h += '<button class="btn pri block" data-act="pin" style="margin-bottom:14px">' + ic('pin') + 'Добавить виджет на экран</button>';
  h += '<h2 class="sec" style="margin-top:0">Темы</h2><div class="presetrow">' + PRESETS.map(function (p) {
    return '<button class="preset' + (s.preset === p.id ? ' on' : '') + '" data-act="preset" data-id="' + p.id + '" style="--pa:' + p.s.accent + '"><i style="background:linear-gradient(' + p.s.angle + 'deg,' + p.s.bg1 + ',' + p.s.bg2 + ')"></i>' + p.n + '</button>';
  }).join('') + '</div>';
  h += '<h2 class="sec">Цвета</h2><div class="card">' +
    ctlColor('Фон · начало', 'bg1', s.bg1) + ctlColor('Фон · конец', 'bg2', s.bg2) +
    ctlColor('Текст', 'text', s.text) + ctlColor('Акцент', 'accent', s.accent) +
    '<div class="rowbtns mt8"><button class="btn sm ghost grow" data-act="swap">' + ic('reset') + 'Поменять фон местами</button></div></div>';
  h += '<h2 class="sec">Форма и стиль</h2><div class="card">' +
    ctlRange('Угол градиента', 'angle', 0, 360, 5, s.angle, '°') +
    ctlRange('Скругление углов', 'radius', 0, 34, 1, s.radius, 'dp') +
    ctlRange('Непрозрачность фона', 'alpha', 40, 100, 1, Math.round(s.alpha * 100), '%') +
    ctlRange('Размер текста', 'font', 80, 135, 5, Math.round(s.font * 100), '%') +
    '<div class="ctl"><div class="cl"><b>Рамка-акцент</b><span>тонкая обводка по контуру</span></div><button class="tgl' + (s.border ? ' on' : '') + '" data-act="tgl" data-key="border" aria-label="Рамка"></button></div></div>';
  h += '<h2 class="sec">Поведение</h2><div class="card">' +
    '<div class="ctl"><div class="cl"><b>Режим виджета</b><span>авто: список, а если сжать — «следующий урок»</span></div>' +
    '<select class="sel" data-inp="mode"><option value="auto"' + (s.mode === 'auto' ? ' selected' : '') + '>Авто</option><option value="list"' + (s.mode === 'list' ? ' selected' : '') + '>Список</option><option value="next"' + (s.mode === 'next' ? ' selected' : '') + '>Следующий</option></select></div>' +
    ctlTgl('Шапка с датой', 'день недели и число', 'header', s.header) +
    ctlTgl('Показывать время', 'начало – конец урока', 'times', s.times) +
    ctlTgl('Показывать кабинеты', 'где идёт урок', 'rooms', s.rooms) +
    ctlTgl('Подсветка текущего', 'выделять урок, который идёт', 'glow', s.glow) +
    ctlTgl('Гасить прошедшие', 'прошедшие уроки бледнее', 'dim', s.dim) + '</div>';
  h += '<div class="rowbtns"><button class="btn grow" data-act="theme-random">' + ic('dice') + 'Случайная тема</button>' +
    '<button class="btn ghost" data-act="theme-reset">' + ic('reset') + 'Сброс</button></div>';
  h += '<h2 class="sec">Данные</h2><div class="card"><div class="rowbtns">' +
    '<button class="btn sm grow" data-act="backup-share">' + ic('share') + 'Поделиться копией</button>' +
    '<button class="btn sm grow" data-act="backup-copy">' + ic('copy') + 'Копия в буфер</button></div>' +
    '<p class="kbd mt8">JSON-копия хранит уроки, особые даты и тему виджета. Восстановление — во вкладке «Импорт».</p></div>';
  h += '<div class="foot">Виджет обновляется сам: при правках, в полночь и каждые 30 минут.<br>Растяни его за края — количество строк подстроится.</div>';
  return h;
}
function ctlColor(t, key, val) {
  return '<div class="ctl"><div class="cl"><b>' + t + '</b><span data-val="' + key + '">' + val.toUpperCase() + '</span></div>' +
    '<button class="cswatch" style="background:' + val + '" data-act="color" data-slot="' + key + '" aria-label="' + t + '"></button></div>';
}
function ctlRange(t, key, min, max, step, val, unit) {
  return '<div class="ctl" style="flex-wrap:wrap"><div class="cl"><b>' + t + '</b></div><span class="cv" data-val="' + key + '">' + val + unit + '</span>' +
    '<div class="rng" style="flex-basis:100%"><input type="range" min="' + min + '" max="' + max + '" step="' + step + '" value="' + val + '" data-inp="set" data-key="' + key + '" data-unit="' + unit + '"></div></div>';
}
function ctlTgl(t, s, key, on) {
  return '<div class="ctl"><div class="cl"><b>' + t + '</b><span>' + s + '</span></div><button class="tgl' + (on ? ' on' : '') + '" data-act="tgl" data-key="' + key + '" aria-label="' + t + '"></button></div>';
}
function renderPreview() {
  var box = $('#wprev'); if (!box || !D) return;
  var s = S(), t = lessonsOn(new Date()), st = stateOf(t.list);
  var isNext = s.mode === 'next';
  var border = s.border ? 'border:1.5px solid ' + hexA(s.accent, 0.55) + ';' : '';
  var h = '<div class="wprev" style="--wf:' + s.font + ';border-radius:' + s.radius + 'px;' + border + 'color:' + s.text + '">' +
    '<div class="wbg" style="background:linear-gradient(' + s.angle + 'deg,' + s.bg1 + ',' + s.bg2 + ');opacity:' + s.alpha + '"></div><div class="win">';
  if (!isNext) {
    if (s.header) h += '<div class="wh"><b>' + DAYS[isoDay(new Date())] + '</b><span>' + ruLong(new Date()) + '</span>' + (t.ovr ? '<em style="color:' + s.accent + '">изменён</em>' : '') + '</div>';
    if (!t.list.length) h += '<div style="padding:14px 0;text-align:center;opacity:.75;font-size:calc(14px*var(--wf))">Сегодня уроков нет ✨</div>';
    t.list.slice(0, 4).forEach(function (l, i) {
      var cur = s.glow && i === st.cur;
      var past = s.dim && ((st.cur >= 0 && i < st.cur) || (st.cur < 0 && st.next >= 0 && i < st.next));
      var sub = subLine(l, s.times, s.rooms);
      h += '<div class="wr' + (past ? ' past' : '') + '"' + (cur ? ' style="background:' + hexA(s.accent, 0.16) + '"' : '') + '>' +
        '<span class="no">' + (i + 1) + '</span><span class="bar" style="background:' + subjectColor(l.name) + '"></span>' +
        '<span class="tx"><b>' + esc(l.name) + '</b>' + (sub ? '<span>' + esc(sub) + '</span>' : '') + '</span>' +
        (cur ? '<span class="now" style="color:' + s.accent + '">СЕЙЧАС</span>' : '') + '</div>';
    });
    var foot = st.cur >= 0 ? 'Идёт: ' + t.list[st.cur].name : st.next >= 0 ? 'Далее: ' + (t.list[st.next].start ? t.list[st.next].start + ' · ' : '') + t.list[st.next].name : (t.list.length ? 'Уроки закончены ✓' : 'Свободный день');
    h += '<div class="wf" style="' + (st.cur >= 0 ? 'color:' + s.accent : '') + '">' + esc(foot) + (t.list.length > 4 ? ' · ещё ' + (t.list.length - 4) : '') + '</div>';
  } else {
    var cur2 = st.cur >= 0 ? t.list[st.cur] : null, nx = st.next >= 0 ? t.list[st.next] : null;
    h += '<div class="wh"><span>' + DAYS[isoDay(new Date())] + ' · ' + ruLong(new Date()) + (t.ovr ? ' · изменён' : '') + '</span></div>';
    if (cur2) h += '<div class="big">' + esc(cur2.name) + '</div><div class="bt" style="color:' + s.accent + '">Идёт · до ' + esc(cur2.end || '…') + '</div><div class="bs">' + esc(subLine(cur2, false, true)) + '</div>' + (nx ? '<div class="wf">Потом: ' + esc(nx.name) + '</div>' : '');
    else if (nx) h += '<div class="big">' + esc(nx.name) + '</div><div class="bt" style="color:' + s.accent + '">В ' + esc(nx.start) + ' · через ' + Math.max(0, hm(nx.start) - nowMin()) + ' мин</div><div class="bs">' + esc(subLine(nx, false, true)) + '</div>';
    else h += '<div class="big">' + (t.list.length ? 'Уроки закончены' : 'Уроков нет ✨') + '</div><div class="bt" style="color:' + s.accent + '">' + (t.list.length ? 'Можно отдыхать ✓' : 'Свободный день') + '</div>';
  }
  h += '</div></div>';
  box.innerHTML = h;
}
function hexA(hex, a) {
  var r = parseInt(hex.slice(1, 3), 16), g = parseInt(hex.slice(3, 5), 16), b = parseInt(hex.slice(5, 7), 16);
  return 'rgba(' + r + ',' + g + ',' + b + ',' + a + ')';
}
function openColor(slot) {
  UI.colorSlot = slot;
  var cur = S()[slot];
  var p = $('#pop');
  p.classList.remove('hidden');
  p.innerHTML = '<div class="sheet"><h3>Цвет · ' + ({bg1:'фон начало',bg2:'фон конец',text:'текст',accent:'акцент'})[slot] + '</h3>' +
    '<div class="pgrid">' + SWATCHES.map(function (c) {
      return '<button style="background:' + c + '" class="' + (c.toLowerCase() === String(cur).toLowerCase() ? 'on' : '') + '" data-act="pick" data-hex="' + c + '" aria-label="' + c + '"></button>';
    }).join('') + '</div>' +
    '<div class="hexrow"><input data-inp="hex" maxlength="7" value="' + esc(cur) + '" placeholder="#1A2B3C"><button class="btn sm pri" data-act="hex-ok">OK</button></div>' +
    '<div class="rowbtns mt12"><button class="btn ghost block" data-act="pop-close">Закрыть</button></div></div>';
}
function closePop() { $('#pop').classList.add('hidden'); UI.colorSlot = null; }
var modalFn = null;
function modal(title, body, ok, fn) {
  modalFn = fn;
  var w = $('#modalWrap');
  w.classList.remove('hidden');
  w.innerHTML = '<div class="sheet"><h3>' + esc(title) + '</h3><p>' + body + '</p><div class="rowbtns">' +
    '<button class="btn pri grow" data-act="modal-ok">' + esc(ok || 'OK') + '</button><button class="btn ghost" data-act="modal-cancel">Отмена</button></div></div>';
}
function closeModal() { $('#modalWrap').classList.add('hidden'); modalFn = null; }
var toastN = 0;
function toast(kind, msg, action) {
  var box = $('#toasts');
  var id = 't' + (++toastN);
  var el = document.createElement('div');
  el.className = 'toast ' + kind; el.id = id;
  el.innerHTML = ic(kind === 'ok' ? 'check' : kind === 'err' ? 'warn' : 'spark') + '<span class="tt">' + esc(msg) + '</span>' +
    (action ? '<button data-act="toast-act" data-t="' + id + '">' + esc(action.label) + '</button>' : '');
  if (action) el._fn = action.fn;
  box.appendChild(el);
  while (box.children.length > 3) box.removeChild(box.firstChild);
  setTimeout(function () {
    var e2 = document.getElementById(id);
    if (e2) { e2.classList.add('bye'); setTimeout(function () { if (e2.parentNode) e2.parentNode.removeChild(e2); }, 320); }
  }, action ? 8000 : 3400);
}
document.addEventListener('click', function (e) {
  var el = e.target.closest('[data-act]');
  if (!el) return;
  var act = el.getAttribute('data-act');
  var list, i, id;
  switch (act) {
    case 'tab': UI.tab = el.getAttribute('data-tab'); hap(8); render(); break;
    case 'pin': doPin(); break;
    case 'coach-ok': D.meta.onboarded = true; save(); render(); break;
    case 'open-day': UI.day = +el.getAttribute('data-day'); UI.ovrEdit = null; UI.tab = 'week'; UI.search = ''; render(); break;
    case 'day': UI.day = +el.getAttribute('data-day'); UI.expanded = null; hap(8); render(); break;
    case 'hit': UI.day = +el.getAttribute('data-day'); UI.search = ''; UI.expanded = el.getAttribute('data-id'); UI.tab = 'week'; render(); break;
    case 'expand': id = el.getAttribute('data-id'); UI.expanded = UI.expanded === id ? null : id; hap(6); rerenderWeekBody(); break;
    case 'add':
      list = curList();
      var nl = { id: uid(), name: '', room: '', start: '', end: '' };
      list.push(nl); UI.expanded = nl.id; save(); rerenderWeekBody();
      setTimeout(function () { var inp = document.querySelector('[data-card="' + nl.id + '"] input[data-f="name"]'); if (inp) inp.focus(); }, 60);
      hap(12); break;
    case 'del':
      id = el.getAttribute('data-id'); list = curList();
      i = list.findIndex(function (x) { return x.id === id; });
      if (i >= 0) { snapshot(); var removed = list.splice(i, 1)[0]; save(); rerenderWeekBody(); toast('ok', 'Удалён: ' + (removed.name || 'урок'), { label: 'Вернуть', fn: doUndo }); hap(16); }
      break;
    case 'move':
      id = el.getAttribute('data-id'); var dir = +el.getAttribute('data-dir'); list = curList();
      i = list.findIndex(function (x) { return x.id === id; });
      if (i >= 0 && i + dir >= 0 && i + dir < list.length) { var tmp = list[i]; list[i] = list[i + dir]; list[i + dir] = tmp; save(); rerenderWeekBody(); hap(8); }
      break;
    case 'cycle-color':
      id = el.getAttribute('data-id'); list = curList();
      var les = list.find(function (x) { return x.id === id; });
      if (les) {
        var curCol = les.color || subjectColor(les.name);
        var ci = PAL8.indexOf(curCol);
        les.color = PAL8[(ci + 1 + PAL8.length) % PAL8.length];
        save(); rerenderWeekBody(); hap(8);
      }
      break;
    case 'bells-fill':
      list = curList(); snapshot();
      list.forEach(function (l, ix) { var b = bell(ix); if (b) { l.start = b.start; l.end = b.end; } });
      save(); rerenderWeekBody(); toast('ok', 'Время проставлено по звонкам', { label: 'Отмена', fn: doUndo }); break;
    case 'copy-day': UI.copyDay = UI.ovrEdit ? null : UI.day; toast('info', UI.copyDay ? 'День ' + DAYS[UI.copyDay] + ' скопирован — открой другой и нажми «Вставить»' : 'Копировать можно только обычный день недели'); render(); break;
    case 'paste-day':
      if (UI.copyDay && UI.copyDay !== UI.day) {
        snapshot();
        D.schedule[String(UI.day)] = (D.schedule[String(UI.copyDay)] || []).map(function (l) { return Object.assign({}, l, { id: uid() }); });
        save(); render(); toast('ok', DAYS[UI.copyDay] + ' → ' + DAYS[UI.day], { label: 'Отмена', fn: doUndo }); hap(14);
      }
      break;
    case 'clear-day':
      list = curList();
      if (!list.length) { toast('info', 'Тут и так пусто'); break; }
      modal('Очистить ' + (UI.ovrEdit ? shortD(UI.ovrEdit) : DAYS[UI.day]) + '?', 'Все уроки ' + (UI.ovrEdit ? 'этой особой даты' : 'этого дня недели') + ' будут удалены. Сразу после можно вернуть.', 'Очистить', function () {
        snapshot();
        if (UI.ovrEdit) D.overrides[UI.ovrEdit] = []; else D.schedule[String(UI.day)] = [];
        save(); render(); toast('ok', 'День очищен', { label: 'Вернуть', fn: doUndo }); hap(18);
      });
      break;
    case 'bell-add': D.bells.push({ start: '15:00', end: '15:45' }); save(); render(); break;
    case 'bell-del': if (D.bells.length > 1) { D.bells.pop(); save(); render(); } break;
    case 'ovr-new': createOverride(($('#ovrDate') || {}).value || todayISO()); break;
    case 'ovr-today': createOverride(todayISO()); break;
    case 'ovr-open': UI.ovrEdit = el.getAttribute('data-date'); UI.tab = 'week'; UI.expanded = null; render(); break;
    case 'ovr-exit': UI.ovrEdit = null; render(); break;
    case 'ovr-del':
      var dt = el.getAttribute('data-date');
      modal('Убрать особый день ' + shortD(dt) + '?', 'Дата снова будет жить по обычному расписанию недели.', 'Убрать', function () {
        snapshot(); delete D.overrides[dt];
        if (UI.ovrEdit === dt) UI.ovrEdit = null;
        save(); render(); toast('ok', 'Особый день убран', { label: 'Вернуть', fn: doUndo });
      });
      break;
    case 'imp-file': if (A) A.pickFile(); else toast('info', 'Выбор файлов работает в приложении на телефоне'); break;
    case 'imp-image': if (A) A.pickImage(); else toast('info', 'Выбор фото работает в приложении на телефоне'); break;
    case 'imp-manual': UI.manualOpen = !UI.manualOpen; render(); if (UI.manualOpen) setTimeout(function () { var t = document.querySelector('.manual'); if (t) t.focus(); }, 80); break;
    case 'imp-parse':
      if (!UI.manual.trim()) { toast('err', 'Сначала вставь текст расписания'); break; }
      buildReview({ kind: 'text', text: UI.manual, name: 'Текст', engine: 'вручную' }); break;
    case 'imp-cancel': if (A) A.cancelImport(); $('#scan').classList.add('hidden'); break;
    case 'rev-close': UI.review = null; render(); break;
    case 'rev-mode': UI.review.mode = el.getAttribute('data-mode'); hap(8); render(); break;
    case 'rev-raw': UI.review.showRaw = !UI.review.showRaw; render(); break;
    case 'rev-del': UI.review.groups[+el.getAttribute('data-g')].rows.splice(+el.getAttribute('data-r'), 1); rerenderRevBody(); break;
    case 'rev-add': UI.review.groups[+el.getAttribute('data-g')].rows.push({ id: uid(), name: '', room: '', start: '', end: '' }); rerenderRevBody(); break;
    case 'rev-gdel': UI.review.groups.splice(+el.getAttribute('data-g'), 1); rerenderRevBody(); break;
    case 'rev-manual': UI.review = null; UI.tab = 'week'; render(); break;
    case 'rev-apply': applyReview(); break;
    case 'preset':
      var p = PRESETS.find(function (x) { return x.id === el.getAttribute('data-id'); });
      if (p) { Object.assign(D.settings, p.s); D.settings.preset = p.id; save(); render(); hap(12); }
      break;
    case 'color': openColor(el.getAttribute('data-slot')); break;
    case 'pick': setWidgetColor(el.getAttribute('data-hex')); break;
    case 'hex-ok':
      var hv = ($('#pop input[data-inp="hex"]') || {}).value || '';
      if (/^#[0-9a-fA-F]{6}$/.test(hv.trim())) setWidgetColor(hv.trim());
      else toast('err', 'Нужен формат #1A2B3C');
      break;
    case 'pop-close': closePop(); render(); break;
    case 'swap': var b1 = S().bg1; S().bg1 = S().bg2; S().bg2 = b1; S().preset = 'custom'; save(); render(); break;
    case 'tgl':
      var k = el.getAttribute('data-key');
      S()[k] = !S()[k]; el.classList.toggle('on', S()[k]); saveSoon(); renderPreview(); hap(8); break;
    case 'theme-random': randomTheme(); break;
    case 'theme-reset':
      modal('Сбросить оформление?', 'Цвета и параметры виджета вернутся к теме «Неон». Расписание не тронется.', 'Сбросить', function () {
        D.settings = Object.assign({}, DEF_SET); save(); render(); toast('ok', 'Тема сброшена');
      });
      break;
    case 'backup-share':
      if (A) A.shareText('Расписание — копия', JSON.stringify(D));
      else toast('info', 'В приложении это откроет «Поделиться»');
      break;
    case 'backup-copy':
      if (A) { A.clipboard(JSON.stringify(D)); toast('ok', 'Копия в буфере обмена'); }
      else if (navigator.clipboard) navigator.clipboard.writeText(JSON.stringify(D)).then(function () { toast('ok', 'Копия в буфере обмена'); });
      break;
    case 'wall': UI.wall = (UI.wall + 1) % 3; render(); break;
    case 'modal-ok': var fn = modalFn; closeModal(); if (fn) fn(); break;
    case 'modal-cancel': closeModal(); break;
    case 'toast-act': var te = document.getElementById(el.getAttribute('data-t')); if (te && te._fn) te._fn(); if (te && te.parentNode) te.parentNode.removeChild(te); break;
  }
});
document.addEventListener('input', function (e) {
  var el = e.target;
  var inp = el.getAttribute && el.getAttribute('data-inp');
  if (!inp) return;
  if (inp === 'les') {
    var id = el.getAttribute('data-id'), f = el.getAttribute('data-f');
    var l = curList().find(function (x) { return x.id === id; });
    if (!l) return;
    l[f] = el.value;
    if (f === 'name') delete l.color;
    saveSoon();
    var card = el.closest('.lcard');
    if (card) {
      var ix = curList().findIndex(function (x) { return x.id === id; });
      var fl = fillTimes(curList())[ix] || l;
      var sum = card.querySelector('.lsum'); if (sum) sum.textContent = subLine(fl, true, true) || 'время по звонкам';
      if (f === 'name') {
        var nm = card.querySelector('.lname'); if (nm) nm.textContent = l.name || 'Новый урок';
        var col = l.color || subjectColor(l.name);
        var no = card.querySelector('.no'); if (no) no.style.background = col;
        var cb = card.querySelector('.mini.color'); if (cb) cb.style.background = col;
      }
    }
  } else if (inp === 'bell') {
    var bi = +el.getAttribute('data-i');
    if (D.bells[bi]) { D.bells[bi][el.getAttribute('data-f')] = el.value; saveSoon(); }
  } else if (inp === 'search') {
    UI.search = el.value;
    var wb = $('#weekBody'); if (wb) wb.innerHTML = weekBody();
  } else if (inp === 'manual') {
    UI.manual = el.value;
  } else if (inp === 'set') {
    var key = el.getAttribute('data-key'), v = +el.value;
    if (key === 'alpha') D.settings.alpha = v / 100;
    else if (key === 'font') D.settings.font = v / 100;
    else D.settings[key] = v;
    D.settings.preset = 'custom';
    var lbl = document.querySelector('[data-val="' + key + '"]');
    if (lbl) lbl.textContent = v + el.getAttribute('data-unit');
    saveSoon(); renderPreview();
  } else if (inp === 'rev') {
    var g = UI.review.groups[+el.getAttribute('data-g')];
    var row = g && g.rows[+el.getAttribute('data-r')];
    if (row) row[el.getAttribute('data-f')] = el.value;
  }
});
document.addEventListener('change', function (e) {
  var el = e.target;
  var inp = el.getAttribute && el.getAttribute('data-inp');
  if (!inp) return;
  if (inp === 'mode') { D.settings.mode = el.value; save(); renderPreview(); hap(8); }
  else if (inp === 'rev-day') UI.review.day = +el.value;
  else if (inp === 'rev-date') UI.review.date = el.value || todayISO();
  else if (inp === 'rev-gday') { UI.review.groups[+el.getAttribute('data-g')].day = +el.value; hap(6); }
  else if (inp === 'les' || inp === 'bell') { save(); if (UI.tab === 'today') render(); }
});
function rerenderWeekBody() {
  var wb = $('#weekBody');
  if (wb) { wb.innerHTML = weekBody(); }
  else render();
}
function rerenderRevBody() { var rb = $('#revBody'); if (rb) rb.innerHTML = revBody(); }
function setWidgetColor(hex) {
  if (!UI.colorSlot) return;
  S()[UI.colorSlot] = hex.toUpperCase();
  S().preset = 'custom';
  save(); hap(10);
  closePop(); render();
}
function randomTheme() {
  var h = Math.floor(Math.random() * 360);
  var h2 = (h + 40 + Math.random() * 80) % 360;
  var ah = (h + 150 + Math.random() * 60) % 360;
  D.settings.bg1 = hsl(h, 55 + Math.random() * 20, 10 + Math.random() * 8);
  D.settings.bg2 = hsl(h2, 60 + Math.random() * 20, 22 + Math.random() * 12);
  D.settings.accent = hsl(ah, 90, 62);
  D.settings.text = '#F2F4FF';
  D.settings.angle = Math.floor(Math.random() * 8) * 45;
  D.settings.preset = 'custom';
  save(); render(); hap(16);
  toast('ok', 'Свежая тема готова 🎲');
}
function hsl(h, s, l) {
  s /= 100; l /= 100;
  var k = function (n) { return (n + h / 30) % 12; };
  var a = s * Math.min(l, 1 - l);
  var f = function (n) { var c = l - a * Math.max(-1, Math.min(k(n) - 3, Math.min(9 - k(n), 1))); return Math.round(255 * c); };
  var to = function (x) { return ('0' + x.toString(16)).slice(-2); };
  return '#' + to(f(0)) + to(f(8)) + to(f(4));
}
function createOverride(dateISO) {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(dateISO)) { toast('err', 'Выбери дату'); return; }
  if (!D.overrides[dateISO]) {
    var base = D.schedule[String(isoDay(parseISO(dateISO)))] || [];
    D.overrides[dateISO] = base.map(function (l) { return Object.assign({}, l, { id: uid() }); });
    save();
    toast('ok', 'Особый день ' + shortD(dateISO) + ' создан — правь только его');
  }
  UI.ovrEdit = dateISO; UI.tab = 'week'; UI.expanded = null; render(); hap(14);
}
function applyReview() {
  var r = UI.review;
  var groups = r.groups.map(function (g) {
    return { day: g.day, rows: g.rows.filter(function (x) { return x.name && x.name.trim(); }).map(function (x) { return { id: uid(), name: x.name.trim(), room: (x.room || '').trim(), start: x.start || '', end: x.end || '' }; }) };
  }).filter(function (g) { return g.rows.length; });
  if (!groups.length) { toast('err', 'Нет ни одного урока с названием — заполни хотя бы один'); return; }
  snapshot();
  var msg = '';
  if (r.mode === 'week') {
    var days = [];
    groups.forEach(function (g) { D.schedule[String(g.day)] = g.rows; days.push(DSHORT[g.day]); });
    msg = 'Обновлены дни: ' + days.join(', ');
    UI.tab = 'week'; UI.day = groups[0].day; UI.ovrEdit = null;
  } else if (r.mode === 'day') {
    var all = []; groups.forEach(function (g) { all = all.concat(g.rows); });
    D.schedule[String(r.day)] = all;
    msg = DAYS[r.day] + ': ' + all.length + ' ' + plural(all.length, 'урок', 'урока', 'уроков');
    UI.tab = 'week'; UI.day = r.day; UI.ovrEdit = null;
  } else {
    var all2 = []; groups.forEach(function (g) { all2 = all2.concat(g.rows); });
    D.overrides[r.date] = all2;
    msg = 'Особый день ' + shortD(r.date) + ': ' + all2.length + ' ' + plural(all2.length, 'урок', 'урока', 'уроков');
    UI.ovrEdit = r.date; UI.tab = 'week';
  }
  UI.review = null; UI.manual = ''; UI.manualOpen = false;
  save(); render(); hap(20);
  toast('ok', msg + ' · виджет обновлён', { label: 'Отмена', fn: doUndo });
}
function doPin() {
  hap(14);
  if (A) {
    var res = null;
    try { res = JSON.parse(A.pinWidget()); } catch (e) {}
    if (res && res.launched) { toast('info', 'Подтверди добавление виджета на рабочем столе'); return; }
  }
  modal('Как добавить виджет', '1. Зажми пустое место на рабочем столе.<br>2. Выбери <b>«Виджеты»</b>.<br>3. Найди <b>«Расписание уроков»</b> и перетащи на экран.<br>4. Потяни за края — виджет подстроит размер.', 'Понятно', function () {});
}
boot();
EOF_JS

curl -fsSL --retry 3 -o app/src/main/assets/tessdata/rus.traineddata https://raw.githubusercontent.com/tesseract-ocr/tessdata_fast/main/rus.traineddata
curl -fsSL --retry 3 -o app/src/main/assets/tessdata/eng.traineddata https://raw.githubusercontent.com/tesseract-ocr/tessdata_fast/main/eng.traineddata

if [ ! -f signing/keystore.jks ]; then
  keytool -genkeypair -keystore signing/keystore.jks -storepass raspisanie -keypass raspisanie \
    -alias raspisanie -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Raspisanie, C=RU"
fi

echo "Проект сгенерирован."
