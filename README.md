<img src="assets/snack_box.png" alt="ไอคอนกล่องขนม SnackTrend Box" width="96">

# SnackTrend Box

SnackTrend Box เป็นแอปต้นแบบบน **Android และเว็บ** สำหรับคนที่อยากลองขนมใหม่ ๆ หรือมีงบในใจแต่ยังเลือกไม่ถูก ผู้ใช้เริ่มจากหมวดที่สนใจ ดูราคาต่อชิ้น จัดตะกร้าเองหรือเลือกกล่องสุ่ม แล้วกลับมาดูรายการที่เคยเลือกและคะแนนสะสมได้จากบัญชีเดียว

**[ดาวน์โหลดรายงานฉบับละเอียด (Word)](docs/SnackTrend-Box-Detailed.docx)** · [วิธีรัน](#quick-start) · [สถาปัตยกรรม](#architecture) · [การทดสอบ](#testing) · [การเผยแพร่เว็บ](#hosting)

> รุ่น 1.0.0 เป็นรุ่นสาธิต การยืนยันคำสั่งซื้อบันทึกข้อมูลใน Firestore โดยไม่มีการเรียกเก็บเงินจริง หน้า QR ใช้ผลสแกนจำลอง และสถานะกล่องใช้สาธิตการติดตามรายการ

## ลองจัดตะกร้าด้วยงบ 100 บาท

สมมติว่าอยากได้ขนมสามชนิดไว้แบ่งกินระหว่างวัน เปิด **Home → Affordable** เพื่อดูสินค้าหมวดราคาประหยัด แล้วเลือกจำนวนในหน้า **Shop** ก่อนเพิ่มลงตะกร้า

| รายการจากร้านค้าตัวอย่าง | ราคาต่อห่อ | จำนวน | รวม |
| --- | ---: | ---: | ---: |
| กล้วยน้ำว้าอบพลังงานแสงอาทิตย์ | 25 บาท | 2 | 50 บาท |
| ถั่วรวมอบเกลือโซเดียมต่ำ | 20 บาท | 1 | 20 บาท |
| ฟักทองอบกรอบแคลต่ำ | 30 บาท | 1 | 30 บาท |
| **ยอดรวม** | | **4 ห่อ** | **100 บาท** |

เปิด **Profile** เพื่อทบทวนตะกร้า หากต้องการกันเงินไว้ 20 บาท ให้นำถั่วรวมออก ยอดจะเหลือ 80 บาท เมื่อยืนยันรายการจำลอง ระบบจะบันทึกประวัติ ล้างตะกร้า และเพิ่ม 8 คะแนนจากยอด 80 บาท หากยืนยันรายการเดิมที่ 100 บาท จะได้รับ 10 คะแนน

## หน้าหลักทั้ง 5 หน้า

| หน้า | ใช้ทำอะไร | ตัวอย่าง |
| --- | --- | --- |
| **Home** | ค้นหาด้วยชื่อหรือเลือกหมวด Healthy, Trendy, Affordable และ Surprise | ค้นหา “กราโนล่า” แล้วเปิดรายการที่ตรงกับคำค้นใน Shop |
| **Box** | ดูข้อมูลกล่อง สถานะ และรายละเอียดที่เกี่ยวข้อง | เปิดกล่องเพื่อดูรายละเอียดและลองขั้นตอนสแกน QR |
| **Shop** | กรองสินค้า อ่านรายละเอียด เลือกจำนวน หรือสมัครแพ็กเกจ | เปรียบเทียบกล่อง Mini ราคา 199 บาท กับกล่องพรีเมียมราคา 399 บาท |
| **Rewards** | ดูคะแนน ทำภารกิจ และทดลองแลกรางวัล | เช็กอินรับ 10 คะแนน หรือทำภารกิจรีวิวรับ 50 คะแนน |
| **Profile** | ดูตะกร้า ประวัติคำสั่งซื้อ และการตั้งค่าบัญชี | ย้อนดูจำนวนที่เคยซื้อ เปลี่ยนภาษาไทยหรืออังกฤษ และเลือกโหมดสว่างหรือมืด |

<a id="architecture"></a>

## สถาปัตยกรรมระบบ

Android และเว็บใช้หน้าจอและตรรกะร่วมกันใน Flutter ส่วนการลงชื่อเข้าใช้ด้วย Google ใช้วิธีที่เหมาะกับแต่ละแพลตฟอร์ม เว็บเปิดหน้าต่างยืนยันตัวตนผ่าน Firebase Auth ส่วน Android รับข้อมูลยืนยันตัวตนจาก Google Sign-In แล้วส่งให้ Firebase Auth

```mermaid
flowchart TB
    W["เว็บเบราว์เซอร์"] --> F["Flutter / Dart"]
    A["Android"] --> F
    F <-->|"บัญชีและสถานะการเข้าสู่ระบบ"| Auth["Firebase Authentication"]
    F <-->|"ข้อมูลสมาชิกและรายการสั่งซื้อ"| DB["Cloud Firestore"]
    F <-->|"ภาษาและโหมดสี"| Local["SharedPreferences"]
```

### เมื่อผู้ใช้ยืนยันรายการ

1. หน้าตะกร้าส่งยอดรวมให้ `checkout()` ใน [lib/main.dart](lib/main.dart)
2. แอปคัดลอกรายการในตะกร้าไปยังประวัติ พร้อมวันที่ ยอดรวม และสถานะเริ่มต้น
3. แอปคำนวณคะแนนเพิ่มด้วย `total ~/ 10` โดยปัดเศษลง เช่น 99 บาทได้ 9 คะแนน
4. แอปส่งประวัติใหม่ ตะกร้าว่าง และคะแนนใหม่ไปอัปเดตในเอกสารสมาชิกเดียวกัน หน้าจอรับข้อมูลผ่านตัวติดตามการเปลี่ยนแปลงของ Firestore

### ข้อมูลที่จัดเก็บ

| ตำแหน่ง | ฟิลด์ | ความหมาย |
| --- | --- | --- |
| `users/{documentId}` | `userName`, `plan`, `points` | ชื่อที่แสดง แพ็กเกจ และยอดคะแนน บัญชีใหม่เริ่มที่ 1,250 คะแนนสำหรับทดลอง |
| เอกสารสมาชิกเดียวกัน | `cart` | รายการสินค้า แต่ละรายการมี `name`, `price` และ `quantity` |
| เอกสารสมาชิกเดียวกัน | `history` | รายการย้อนหลัง ประกอบด้วย `date`, `items`, `total` และ `status` |
| เอกสารสมาชิกเดียวกัน | `checkin`, `review` | สถานะภารกิจในรุ่นสาธิต แอปรีเซ็ตค่าเมื่อโหลดข้อมูลสมาชิกเดิมเข้าสู่หน้าหลัก |
| SharedPreferences | `language`, `isDarkMode` | ภาษากับโหมดสีของอุปกรณ์นั้น |

รายการสินค้าและราคาอยู่ใน [shop_screen.dart](lib/screens/shop_screen.dart) ส่วนตะกร้าและประวัติผูกกับบัญชีผู้ใช้ จึงแก้ข้อมูลสินค้าตัวอย่างได้จากซอร์สโดยตรง

**ข้อควรตรวจสอบก่อนเปิดให้ผู้ใช้จริง** บัญชีรหัสผ่านใช้ข้อความหน้า `@` ของอีเมลเป็นรหัสเอกสาร ส่วนบัญชี Google อย่างเดียวใช้ Firebase UID อีเมลต่างโดเมนที่มีชื่อหน้า `@` เหมือนกันจึงอาจอ้างถึงเอกสารเดียวกัน ควรวางแผนย้ายข้อมูลเดิมไปใช้ UID ตรวจเจ้าของเอกสาร และทดสอบ Firestore Rules ด้วยบัญชีแยกกัน ก่อนใช้คะแนนหรือรับคำสั่งซื้อจริง ควรให้เซิร์ฟเวอร์ตรวจราคาและคะแนนอีกครั้ง

<a id="quick-start"></a>

## เริ่มต้นใช้งานสำหรับนักพัฒนา

### เครื่องมือที่ใช้

| เครื่องมือ | รายละเอียด |
| --- | --- |
| Flutter และ Dart | รุ่นที่ใช้สร้างต้นแบบคือ Flutter 3.41.6 และ Dart 3.11.4 โดย [pubspec.yaml](pubspec.yaml) กำหนด Dart `^3.11.0` |
| เว็บ | Chrome สำหรับรันและตรวจการเข้าสู่ระบบ |
| Android | Android SDK, JDK และเครื่องจริงหรือ Emulator ที่รองรับ Android 7.0 (API 24) ขึ้นไปสำหรับ APK ที่ตรวจแล้ว |
| Firebase | Authentication และ Cloud Firestore สำหรับข้อมูลบัญชี ใช้ Firebase CLI เมื่อต้องการเผยแพร่เว็บ |

### 1. ดาวน์โหลดและติดตั้งแพ็กเกจ

```powershell
git clone https://github.com/icekung11/Snack-trend-box.git
Set-Location Snack-trend-box
flutter doctor -v
flutter pub get
flutter devices
```

### 2. ตรวจการตั้งค่า Firebase

แอปอ่านค่าของแต่ละแพลตฟอร์มจาก [firebase_options.dart](lib/firebase_options.dart) เมื่อเริ่มทำงาน การทดลองสมัครบัญชีหรือยืนยันรายการจะเขียนข้อมูลลงโปรเจกต์ที่ระบุในไฟล์นี้ ควรใช้โปรเจกต์ทดสอบที่คุณดูแลได้

- **อีเมลและรหัสผ่าน** เปิด Email/Password ใน Firebase Authentication และสร้างฐานข้อมูล Cloud Firestore พร้อมกำหนดสิทธิ์ให้สอดคล้องกับบัญชีทดสอบ
- **Google บนเว็บ** เปิด Google ใน Sign-in method และตรวจ Authorized domains ให้มีโดเมนที่ใช้ทดสอบ รวมถึง `localhost` เมื่อรันในเครื่อง
- **Google บน Android** ตรวจให้ชื่อแพ็กเกจ `com.example.snack_trend_box` ตรงกับ [การตั้งค่า Android](android/app/build.gradle.kts) และลงทะเบียน SHA-1 ของคีย์ที่ใช้เซ็น APK ใน Firebase
- **เมื่อเปลี่ยนโปรเจกต์** สร้าง `firebase_options.dart` ใหม่ด้วย FlutterFire CLI แล้วปรับ `_androidGoogleServerClientId` ใน [login_screen.dart](lib/screens/login_screen.dart) ให้ตรงกับ Web OAuth client ID ของโปรเจกต์เดียวกัน

เมื่อต้องการดู SHA-1 ของ debug build บน Windows ให้รันจากโฟลเดอร์หลักหลัง Flutter เตรียม Gradle wrapper แล้ว

```powershell
Push-Location android
.\gradlew.bat signingReport
Pop-Location
```

### 3. รันบนเว็บหรือ Android

```powershell
# เปิดเว็บใน Chrome
flutter run -d chrome
```

สำหรับ Android ให้เปิด Emulator หรือเชื่อมต่อโทรศัพท์ที่เปิด USB debugging แล้วคัดลอก Device ID จากรายการอุปกรณ์

```powershell
flutter devices
$deviceId = Read-Host "Android device ID"
flutter run -d $deviceId
```

## โครงสร้างซอร์ส

| ไฟล์หรือโฟลเดอร์ | จุดที่ควรเริ่มอ่าน |
| --- | --- |
| [lib/main.dart](lib/main.dart) | เริ่ม Firebase จัดการสถานะ การนำทาง ตะกร้า และคะแนน |
| [Login](lib/screens/login_screen.dart) และ [Register](lib/screens/register_screen.dart) | ตรวจฟอร์ม สมัครสมาชิก และเข้าสู่ระบบ |
| [Home](lib/screens/home_screen.dart) และ [Shop](lib/screens/shop_screen.dart) | ส่งคำค้น กรองสินค้า และเลือกจำนวน |
| [My Box](lib/screens/my_box_screen.dart) และ [QR Scanner](lib/screens/qr_scanner_screen.dart) | ข้อมูลกล่องและการสแกนจำลอง |
| [Rewards](lib/screens/rewards_screen.dart) และ [Profile](lib/screens/profile_screen.dart) | ภารกิจ รางวัล ตะกร้า และประวัติ |
| [lib/utils/translations.dart](lib/utils/translations.dart) | ข้อความภาษาไทยและอังกฤษ |
| [lib/snack_logo.dart](lib/snack_logo.dart) และ [assets/snack_box.png](assets/snack_box.png) | ส่วนแสดงโลโก้และรูปต้นฉบับที่แอปใช้ |
| [firebase.json](firebase.json) | กำหนดโฟลเดอร์เว็บและการส่งเส้นทางกลับไปที่ `index.html` |

<a id="testing"></a>

## การตรวจสอบและสร้างไฟล์

```powershell
dart analyze lib
flutter build web --release
flutter build apk --debug
```

| รายการ | ผลที่เคยตรวจได้จากรุ่น 1.0.0 |
| --- | --- |
| ตรวจซอร์ส Dart | ไม่พบ error มีคำแนะนำเกี่ยวกับการใช้ `withOpacity` |
| เว็บ | สร้างไฟล์ใน `build/web/` สำเร็จ |
| Android | สร้าง `build/app/outputs/flutter-apk/app-debug.apk` สำเร็จ ตรวจชื่อแอปและแพ็กเกจด้วย `aapt` แล้ว |

ไฟล์ [widget_test.dart](test/widget_test.dart) ยังเป็นตัวอย่างตัวนับจาก Flutter จึงยังใช้ยืนยันพฤติกรรมของ SnackTrend Box ไม่ได้ ตารางด้านล่างเป็นกรณีที่ควรทดสอบเพิ่มเติม

| กรณีทดสอบ | ผลที่คาดหวัง |
| --- | --- |
| สมัคร ออกจากระบบ แล้วเข้าด้วยบัญชีเดิม | พบข้อมูลสมาชิกและตะกร้าเดิม |
| เลือก Google บนเว็บและมือถือจริง | เข้าหน้าหลักด้วยบัญชีที่เลือก ยกเลิกแล้วกลับหน้าลงชื่อเข้าใช้ได้ |
| เลือก Affordable และจัดตะกร้าตามตัวอย่าง | ได้ขนม 4 ห่อ รวม 100 บาท |
| ยืนยันรายการหนึ่งครั้ง | ประวัติเพิ่มหนึ่งรายการ ตะกร้าว่าง และคะแนนเพิ่ม 10 คะแนน |
| เปิดแอปใหม่บนเครื่องเดิม | ภาษาและโหมดสีตรงกับค่าที่บันทึกไว้ |
| ใช้บัญชีทดสอบสองบัญชี | แต่ละบัญชีเข้าถึงเฉพาะข้อมูลของตนเอง |

<a id="hosting"></a>

## เผยแพร่เว็บด้วย Firebase Hosting

[การตั้งค่า Hosting](firebase.json) ใช้ `build/web` เป็นโฟลเดอร์เผยแพร่ ให้สร้างเว็บใหม่หลังแก้ซอร์ส แล้วทดสอบผ่าน Preview Channel ก่อน คำสั่งนี้สร้าง URL สำหรับตรวจเว็บและเชื่อมต่อบริการของ Firebase project ที่เลือก

```powershell
flutter build web --release
firebase login
firebase projects:list
$projectId = Read-Host "Firebase project ID"
firebase hosting:channel:deploy review --project $projectId
```

เปิด URL ที่ได้เพื่อตรวจหน้าแรก ไอคอน การรีเฟรชหน้า และ Google Sign-In ตรวจว่ารหัสโปรเจกต์ตรงกับปลายทางที่ต้องการ แล้วใช้คำสั่งนี้เมื่อต้องการเผยแพร่เว็บจริง

```powershell
firebase deploy --only hosting --project $projectId
```

คำสั่งนี้เผยแพร่เฉพาะ Hosting การตั้งค่า Authentication และ Firestore Rules ต้องจัดการแยกกัน

## แก้ปัญหาเบื้องต้น

| อาการ | ตรวจจุดใดก่อน |
| --- | --- |
| PowerShell หา `flutter` ไม่พบ | เพิ่มโฟลเดอร์ `flutter\bin` ใน PATH แล้วเปิด PowerShell ใหม่ |
| ไม่พบอุปกรณ์ Android | ตรวจ `flutter doctor -v` และ `flutter devices` แล้วดูว่าโทรศัพท์อนุญาต USB debugging หรือยัง |
| ลงชื่อเข้าใช้ Google บนเว็บไม่ได้ | ตรวจ Authorized domains และการอนุญาตให้เปิดหน้าต่างป๊อปอัป |
| Google ใช้ได้บนเว็บแต่ผิดพลาดบน Android | เทียบ package, SHA-1 ของ build ที่ติดตั้ง และ Web OAuth client ID กับ Firebase project เดียวกัน |
| Firestore แจ้ง `permission-denied` | ตรวจบัญชีที่ลงชื่อเข้าใช้ รหัสเอกสารสมาชิก และเงื่อนไขใน Rules ของโปรเจกต์ทดสอบ |

[คู่มือ Flutter](https://docs.flutter.dev/) · [Firebase สำหรับ Flutter](https://firebase.google.com/docs/flutter/setup) · [ทดสอบเว็บก่อนเผยแพร่](https://firebase.google.com/docs/hosting/test-preview-deploy)
