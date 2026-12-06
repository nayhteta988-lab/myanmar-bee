# မြန်မာ့ပျား – Version 1.0 (Starter Project)

ဤ ZIP သည် Android Flutter App ၏ စတင်တည်ဆောက်ထားသော Source Code ဖြစ်သည်။ APK အဆင်သင့်ဖိုင် မဟုတ်သေးပါ။ Supabase project တစ်ခုနှင့် ချိတ်ဆက်ပြီး build လုပ်ရပါမည်။

## လက်ရှိပါဝင်သောအရာများ
- မြန်မာဘာသာ UI
- ဖုန်းနံပါတ် + Password နှင့် Gmail/Email + Password ဖြင့် Sign up / Login
- အကောင့်ဖွင့်ချိန်တွင် အမည်သိမ်းဆည်းခြင်း
- Home၊ ဈေးနှုန်း၊ ဗီဒီယို၊ ဈေးကွက်၊ Profile မျက်နှာပြင်များ၏ အခြေခံ UI
- Admin Control Panel အခြေခံမျက်နှာပြင်
- Supabase PostgreSQL schema နှင့် Row Level Security policies
- User / Moderator / Admin / Super Admin role structure

## လိုအပ်သောအရာများ
- Flutter SDK (3.22 သို့မဟုတ် အသစ်)
- Android Studio သို့မဟုတ် Android SDK
- Supabase project
- Android ဖုန်းတစ်လုံး (စမ်းသပ်ရန်)

## Supabase ချိတ်ဆက်နည်း

ဤ Project အတွက် URL: `https://ehqrcbyqvignoijowiet.supabase.co`

Flutter initialize တွင် `publishableKey` ကို အသုံးပြုထားသည်။ Publishable Key ကို build command မှတစ်ဆင့် ပေးပါ။ Secret/service_role key ကို App ထဲ မထည့်ပါနှင့်။
1. Supabase တွင် Project အသစ်တစ်ခု ဖန်တီးပါ။
2. Project > SQL Editor ထဲတွင် `supabase/schema.sql` ဖိုင်တစ်ခုလုံးကို Run လုပ်ပါ။
3. Authentication > Providers > Phone ကို ဖွင့်ပါ။
4. သင်လိုချင်သည့် ချက်ချင်းအသုံးပြုနိုင်သည့် signup flow အတွက် Phone confirmation ကို ပိတ်ထားရန် (Supabase project policy/availability အလိုက်) လိုအပ်နိုင်သည်။ Phone confirmation ပိတ်ထားခြင်းသည် ဖုန်းနံပါတ်ပိုင်ဆိုင်မှုကို အတည်မပြုနိုင်သေးသဖြင့် production မတင်မီ OTP verification ထည့်ရန် အကြံပြုသည်။
5. Project Settings > API မှ Project URL နှင့် Publishable Key ကို ရယူပါ။ `service_role` key ကို မည်သည့်အခါမျှ App ထဲမထည့်ပါနှင့်။
6. Flutter project folder ထဲတွင် အောက်ပါ command များ run ပါ။

```bash
flutter pub get
flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```


## Computer မရှိဘဲ Android ဖုန်းတစ်လုံးတည်းဖြင့် APK တည်ဆောက်နည်း

Project ထဲတွင် GitHub Actions Cloud Build ဖိုင် ထည့်ထားသည်။ GitHub က အွန်လိုင်းပေါ်တွင် APK တည်ဆောက်ပေးမည်။

1. ဖုန်း Browser မှ https://github.com သို့ဝင်ပြီး အကောင့်ဖွင့်/ဝင်ပါ။
2. New repository ကိုနှိပ်ပြီး `myanmar-bee` ဟုအမည်ပေးပါ။ Private ကိုရွေးပြီး Create repository လုပ်ပါ။
3. Source ZIP ကို ဖုန်းထဲ Extract လုပ်ပါ။ GitHub ဝဘ်ဆိုက်မှ ဖိုင်များကို တင်ရန် ခက်ခဲပါက Termux ကို F-Droid မှတစ်ဆင့် တပ်ဆင်ပြီး အောက်ပါ command များကို အသုံးပြုနိုင်သည်။

```bash
# Termux ထဲတွင်
pkg update -y && pkg install git unzip -y
termux-setup-storage
cd ~/storage/downloads
unzip myanmar_bee_v1_source.zip -d myanmar-bee
cd myanmar-bee/myanmar_bee_v1
git init
git branch -M main
git add .
git commit -m "Initial Myanmar Bee app"
git remote add origin https://github.com/YOUR_GITHUB_NAME/myanmar-bee.git
git push -u origin main
```

`YOUR_GITHUB_NAME` ကို သင့် GitHub username ဖြင့် အစားထိုးပါ။ GitHub က password အစား Personal Access Token တောင်းနိုင်သည်။ Token ကို မည်သူ့ကိုမျှ မပေးပါနှင့်။

4. GitHub repository ထဲတွင် Settings > Secrets and variables > Actions > New repository secret သို့ဝင်ပါ။
   - Name: `SUPABASE_URL` ; Value: သင့် Supabase Project URL
   - Name: `SUPABASE_PUBLISHABLE_KEY` ; Value: သင့် Publishable Key
5. Actions tab > `Build Myanmar Bee APK` > Run workflow ကိုနှိပ်ပါ။
6. Build အောင်မြင်လျှင် workflow run ထဲက Artifacts အောက်တွင် `myanmar-bee-android-apk` ကိုနှိပ်ပြီး ZIP ဒေါင်းလုဒ်လုပ်ပါ။ ZIP ကို Extract လုပ်ပြီး `app-release.apk` ကို Install လုပ်ပါ။

**မှတ်ချက်:** GitHub အကောင့်၊ repository နှင့် Actions အသုံးပြုခွင့် လိုအပ်သည်။ Android ဖုန်းပေါ်တွင် Termux command များကို လုပ်ဆောင်ရမည်။ APK ကို ဤနေရာတွင် မတည်ဆောက်ရသေးပါ။ Cloud Build အောင်မြင်မှသာ Install လုပ်နိုင်သော APK ရရှိမည်။

## Super Admin သတ်မှတ်နည်း
1. App မှ သင့်ကိုယ်ပိုင်အကောင့်ကို အရင်ဖွင့်ပါ။
2. Supabase SQL Editor တွင် အောက်ပါ SQL ကို သင့်ဖုန်းနံပါတ်အမှန်ဖြင့် ပြင်ပြီး Run လုပ်ပါ။

```sql
update public.profiles
set role = 'super_admin'
where phone = '+959XXXXXXXXX';
```

3. App မှ Logout လုပ်ပြီး ပြန်ဝင်ပါ။ Admin ခလုတ် ပေါ်လာပါမည်။

**လုံခြုံရေး:** `profiles.role` ကို အသုံးပြုသူကိုယ်တိုင် ပြောင်းလဲခွင့် မပေးထားပါ။ Admin role ပြောင်းလဲမှုကို Supabase SQL Editor ကဲ့သို့ ယုံကြည်စိတ်ချရသော server-side နေရာမှသာ လုပ်ပါ။ Production မတင်မီ role update policy ကို ပိုမိုတင်းကျပ်စွာ ခွဲထုတ်ပြီး automated security tests လုပ်ရန် လိုအပ်သည်။

## APK ထုတ်နည်း
```bash
flutter build apk --release --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```
APK သည် `build/app/outputs/flutter-apk/app-release.apk` တွင် ထွက်လာမည်။

## မပြီးသေးသောအပိုင်းများ
ဤ Starter v1 တွင် ဈေးနှုန်း CRUD, ဗီဒီယို upload/streaming, listing CRUD, push notification, admin user ban/unban UI, audit logging integration, profile editing, password reset, OTP verification, production-grade authorization tests တို့ကို မချိတ်ဆက်ရသေးပါ။ မျက်နှာပြင်နှင့် schema အခြေခံကိုသာ တည်ဆောက်ထားသည်။

## ထုတ်လုပ်ရေးမတင်မီ
- Phone OTP verification နှင့် password reset ထည့်ရန်
- Storage bucket များနှင့် file-size/type limits သတ်မှတ်ရန်
- Video အတွက် transcoding/CDN စီစဉ်ရန်
- Admin action တိုင်းကို server-side authorization ဖြင့် စစ်ရန်
- Database backup, monitoring, privacy policy နှင့် terms ထည့်ရန်
- Super Admin အကောင့်တွင် MFA/အပိုကာကွယ်မှု ထည့်ရန်
