# SnackTrend Box

แอปต้นแบบ Flutter สำหรับเลือกขนม จัดการกล่องขนม และสะสมคะแนน

อ่าน [รายงาน SnackTrend Box ฉบับละเอียด (Word)](docs/SnackTrend-Box-Detailed.docx) สำหรับที่มา การออกแบบ ผลทดสอบ และข้อจำกัด

## รันและสร้างแอป

ใช้ Flutter 3.41.6 และ Dart 3.11.4 หรือ SDK ที่รองรับ pubspec.yaml

~~~powershell
flutter pub get
flutter run -d chrome
flutter build web --release
flutter build apk --debug
~~~

ผลลัพธ์เว็บอยู่ใน build/web และ Android debug APK อยู่ใน build/app/outputs/flutter-apk/app-debug.apk รุ่น debug ใช้ทดลองติดตั้งและทดสอบ ไม่ใช่รุ่นสำหรับ Play Store

## เตรียม Firebase Hosting

1. ติดตั้ง Firebase CLI และเข้าสู่ระบบด้วยบัญชีที่เข้าถึงโปรเจกต์ Firebase ของแอป
2. ตรวจว่า Firebase project ตรงกับ lib/firebase_options.dart และตรวจ Firestore Rules ด้วยบัญชีทดสอบอย่างน้อยสองบัญชี
3. เปิด Email/Password และ Google ใน Firebase Authentication ตามที่ต้องการใช้ จากนั้นตรวจโดเมนของเว็บใน Authorized domains
4. สร้างเว็บและตรวจผ่าน Preview Channel ก่อน เลือกปลายทางจริงเฉพาะเมื่อทดสอบผ่าน

~~~powershell
flutter build web --release
firebase login
firebase hosting:channel:deploy review --project <firebase-project-id>
firebase deploy --only hosting --project <firebase-project-id>
~~~

แทน <firebase-project-id> ด้วย ID จริงของโปรเจกต์ คำสั่งนี้เผยแพร่ Hosting เท่านั้น ไม่เปลี่ยน Firestore Rules หรือการตั้งค่า Auth

สำหรับ Android Google Sign-In ให้ตรวจ applicationId ใน android/app/build.gradle.kts เทียบกับ Android app ใน Firebase และลงทะเบียนลายนิ้วมือ SHA-1 ของใบรับรองที่ใช้เซ็น APK จึงทดสอบเข้าสู่ระบบบนมือถือได้

อ้างอิง [Firebase Hosting](https://firebase.google.com/docs/hosting/quickstart) และ [การทดสอบก่อนเผยแพร่](https://firebase.google.com/docs/hosting/test-preview-deploy)
