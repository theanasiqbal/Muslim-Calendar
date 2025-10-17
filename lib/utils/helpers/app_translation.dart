import "package:get/get_navigation/src/root/internacionalization.dart";

class AppTranslation extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
        "en_US": {
          // -- GLOBAL Texts
          // -- GLOBAL Texts
          "and": "and",
          "skip": "Skip for now",
          "done": "Done",
          "submit": "Submit",
          "appName": "T-Store",
          "tContinue": "Continue",
          "tSelect": "Select",
          "tSuccess": "Success",
          "tError": "Error",
          "tWarning": "Warning",
          "tComingSoon": "Coming Soon",

          "practiseSelect": "Choose Your Practise",
          "sunni": "Sunni",
          "hanafi": "Hanafi",
          "shafi": "Shafi\"i",
          "maliki": "Maliki",
          "hanbali": "Hanbali",
          "shia": "Shia",
          "preferNotToSay": "Prefer Not to Say",

          "languageSelect": "Choose Your Language",

// -- Button texts
          "onBoardingButtonTitle1": "Enable Location permission",
          "onBoardingButtonTitle2": "Continue",
          "onBoardingButtonTitle3": "Continue",

// -- OnBoarding Texts
          "onBoardingTitle1": "Let us guide your moments.",
          "onBoardingTitle2": "Help us personalise your experience.",
          "onBoardingTitle3": "Help us personalise your experience.",

          "onBoardingSubTitle1":
              "Your location helps us serve your faith moments.",
          "onBoardingSubTitle2":
              "Choose your School of Thought to see prayer times that align with your practice.",
          "onBoardingSubTitle3":
              "We'll show prayer times, dates, and reminders in your preferred language.",

// -- Authentication Forms
          "firstName": "First Name",
          "lastName": "Last Name",
          "email": "E-Mail",
          "password": "Password",
          "newPassword": "New Password",
          "username": "Username",
          "phoneNo": "Phone Number",
          "rememberMe": "Remember Me",
          "forgetPassword": "Forget Password?",
          "signIn": "Sign In",
          "createAccount": "Create Account",
          "orSignInWith": "or sign in with",
          "orSignUpWith": "or sign up with",
          "iAgreeTo": "I agree to",
          "privacyPolicy": "Privacy Policy",
          "termsOfUse": "Terms of use",
          "verificationCode": "verificationCode",
          "resendEmail": "Resend Email",
          "resendEmailIn": "Resend email in",

// --More Screen
          "loginRequiredMessage":
              "You need to log in or sign up to update your profile.",
          "changePassword": "Change password",
          "notifications": "Notifications",
          "blogs": "Blogs",
          "about": "About",
          "feedbackSuggestions": "Feedback & Suggestions",
          "deleteAccount": "Delete Account",
          "signOut": "Sign out",
          "guestUser": "Guest User",
          "editProfile": "Edit Profile",
          "loginRegister": "Login / Register",

// --Edit Profile Screen
          "editProfileTitle": "Edit Profile",
          "chooseFromGallery": "Choose from Gallery",
          "takePhoto": "Take Photo",
          "validationErrorTitle": "Validation Error",
          "nameEmptyError": "Name cannot be empty",
          "nameLabel": "Name",
          "saveButton": "Save",

// --Change Password Screen
          "changePasswordTitle": "Change Password",
          "currentPassword": "Current Password",
          "confirmNewPassword": "Confirm New Password",
          "passwordHelperText":
              "At least 8 characters with uppercase, lowercase & number",
          "newPasswordSameError":
              "New password must be different from old password",
          "changePasswordButton": "Change Password",
          "changePasswordInfo":
              "After changing your password, you will be redirected to the login screen to sign in with your new password.",

// --Month calendar popup
          "cannotSelectPastDates": "Cannot select past dates",
          "ok": "OK",

// --Create Event Screen
          "createEventYear": "1447",
          "eventTab": "Event",
          "reminderTab": "Reminder",
          "eventTitle": "Event Title",
          "reminderTitle": "Reminder Title",
          "eventType": "Event Type",
          "reminderType": "Reminder Type",
          "eventDate": "Event Date",
          "reminderDate": "Reminder Date",
          "eventTime": "Event Time",
          "reminderTime": "Reminder Time",
          "eventLocation": "Event Location",
          "eventLocationHint": "Video Conference or Location",
          "repeat": "Repeat",
          "allDay": "All Day",
          "alert": "Alert",
          "tag": "Tag",
          "notes": "Notes",
          "selectDate": "Select date",
          "selectTime": "Select time",
          "endRecurring": "End Recurring",
          "startDate": "Start Date",
          "endDate": "End Date",
          "addButton": "Add",
          "pleaseSelectDate": "Please select a date",
          "pleaseSelectTime": "Please select a time",
          "pleaseSelectEventType": "Please select an event type",
          "pleaseSelectReminderType": "Please select a Reminder type",
          "selectRepeatType": "Select Repeat Type",
          "pleaseSelectRecurringEndDate": "Please select recurring end date",
          "pleaseSelectStartDate": "Please select a Start date",
          "pleaseSelectEndDate": "Please Select a End date",
          "pleaseSelectEndDateReminder": "Please select end date",
          "pleaseEnterEventTitle": "Please enter event title",
          "pleaseEnterReminderTitle": "Please enter reminder title",
          "loginBannerMessage":
              "To save your events and sync them across devices, you'll need to sign up.",
          "loginBannerButton": "Bismillah, let's begin",

// --Edit Event Screen
          "editReminder": "Edit Reminder",
          "editEvent": "Edit Event",
          "selectType": "Select Type",
          "selectAlertType": "Select Alert Type",
          "updateReminder": "Update Reminder",
          "updateEvent": "Update Event",

// --Calendar Settings Screen
          "calendarTitle": "Calendar",
          "signInPrompt": "Sign in",
          "syncCalendarSettingsHint": "(to sync your Calendar Settings)",
          "calendarPreferences": "Calendar Preferences",
          "muslimHolidays": "Muslim Holidays",
          "awarenessSpiritual": "Awareness & Spiritual",
          "communityCulturalObservance": "Community & Cultural Observance",
          "ursLocalSaintsCommemorations": "Urs / Local Saints' Commemorations",
          "calendarSettings": "Calendar Settings",
          "calendarCorrection": "Calendar Correction",

// --Compact calendar
          "noAllDayEvents": "No all-day events or reminders",
          "untitledEvent": "Untitled Event",
          "untitledReminder": "Untitled Reminder",
          "reminderSuffix": "(Reminder)",
          "untitled": "Untitled",

// --Event details screen
          "deleteReminderTitle": "Delete Reminder",
          "deleteEventTitle": "Delete Event",
          "deleteReminderMessage":
              "Are you sure you want to delete this reminder? This action cannot be undone.",
          "deleteEventMessage":
              "Are you sure you want to delete this event? This action cannot be undone.",
          "confirmDelete": "Yes, Delete ",
          "deleteError": "Error",
          "unableToDelete": "Unable to delete {type} at this time",
          "searchTitle": "Search for events",
          "searchSubtitle":
              "Type in the search bar to find your events, reminders, and more",
          "noResultsTitle": "No results found",
          "noResultsSubtitle": "No events or reminders match",
          "event": "Event",
          "reminderDetails": "Reminder Details",
          "eventDetails": "Event Details",
          "edit": "Edit",
          "share": "Share",
          "delete": "Delete",
          "hijriBasedEvent": "Hijri based event",
          "generalReminder": "General Reminder",
          "islamicEvent": "Islamic Event",
          "generalEvent": "General Event",
          "islamicCalendar": "Islamic Calendar",
          "dayOrdinal": "Day of"
        },
        "ur_PK": {
          // -- GLOBAL Texts
          "and": "اور",
          "skip": "ابھی چھوڑ دیں",
          "done": "ہو گیا",
          "submit": "جمع کروائیں",
          "appName": "ٹی اسٹور",
          "tContinue": "جاری رکھیں",
          "tSelect": "منتخب کریں",
          "tSuccess": "کامیابی",
          "tError": "خرابی",
          "tWarning": "انتباہ",
          "tComingSoon": "جلد آرہا ہے",
          "practiseSelect": "اپنے عمل کا انتخاب کریں",
          "sunni": "سنی",
          "hanafi": "حنفی",
          "shafi": "شافعی",
          "maliki": "مالکی",
          "hanbali": "حنبلی",
          "shia": "شیعہ",
          "preferNotToSay": "کہنا پسند نہیں کریں گے",

          "languageSelect": "اپنی زبان منتخب کریں",

          // -- Button texts
          "onBoardingButtonTitle1": "لوکیشن کی اجازت دیں",
          "onBoardingButtonTitle2": "جاری رکھیں",
          "onBoardingButtonTitle3": "جاری رکھیں",

          // -- OnBoarding Texts
          "onBoardingTitle1": "ہمیں آپ کے لمحات کی رہنمائی کرنے دیں۔",
          "onBoardingTitle2": "ہمیں اپنے تجربے کو ذاتی بنانے میں مدد کریں۔",
          "onBoardingTitle3": "ہمیں اپنے تجربے کو ذاتی بنانے میں مدد کریں۔",

          "onBoardingSubTitle1":
              "آپ کا مقام ہمیں آپ کے ایمانی لمحات کی خدمت کرنے میں مدد کرتا ہے۔",
          "onBoardingSubTitle2":
              "اپنے مسلک کو منتخب کریں تاکہ آپ کو اپنے عمل کے مطابق نماز کے اوقات دکھائیں۔",
          "onBoardingSubTitle3":
              "ہم آپ کی ترجیحی زبان میں نماز کے اوقات، تاریخیں اور یاد دہانیاں دکھائیں گے۔",

          // -- Authentication Forms
          "firstName": "پہلا نام",
          "lastName": "آخری نام",
          "email": "ای میل",
          "password": "پاس ورڈ",
          "newPassword": "نیا پاس ورڈ",
          "username": "صارف نام",
          "phoneNo": "فون نمبر",
          "rememberMe": "مجھے یاد رکھیں",
          "forgetPassword": "پاس ورڈ بھول گئے؟",
          "signIn": "سائن ان",
          "createAccount": "اکاؤنٹ بنائیں",
          "orSignInWith": "یا کے ساتھ سائن ان کریں",
          "orSignUpWith": "یا کے ساتھ سائن اپ کریں",
          "iAgreeTo": "میں اس سے متفق ہوں",
          "privacyPolicy": "رازداری کی پالیسی",
          "termsOfUse": "استعمال کی شرائط",
          "verificationCode": "تصدیقی کوڈ",
          "resendEmail": "ای میل دوبارہ بھیجیں",
          "resendEmailIn": "ای میل دوبارہ بھیجیں",
        },
        "ms_MY": {
          // -- GLOBAL Texts
          "and": "dan",
          "skip": "Langkau buat masa ini",
          "done": "Selesai",
          "submit": "Hantar",
          "appName": "T-Store",
          "tContinue": "Teruskan",
          "tSelect": "Pilih",
          "tSuccess": "Berjaya",
          "tError": "Ralat",
          "tWarning": "Amaran",
          "tComingSoon": "Akan Datang",
          "practiseSelect": "Pilih Amalan Anda",
          "sunni": "Sunni",
          "hanafi": "Hanafi",
          "shafi": "Shafi\"i",
          "maliki": "Maliki",
          "hanbali": "Hanbali",
          "shia": "Shia",
          "preferNotToSay": "Lebih Tidak Nak Nyatakan",

          "languageSelect": "Pilih Bahasa Anda",

          // -- Button texts
          "onBoardingButtonTitle1": "Dayakan kebenaran lokasi",
          "onBoardingButtonTitle2": "Teruskan",
          "onBoardingButtonTitle3": "Teruskan",

          // -- OnBoarding Texts
          "onBoardingTitle1": "Biarkan kami membimbing saat-saat anda.",
          "onBoardingTitle2": "Bantu kami menyesuaikan pengalaman anda.",
          "onBoardingTitle3": "Bantu kami menyesuaikan pengalaman anda.",

          "onBoardingSubTitle1":
              "Lokasi anda membantu kami menyajikan momen keimanan anda.",
          "onBoardingSubTitle2":
              "Pilih Mazhab anda untuk melihat waktu solat yang selari dengan amalan anda.",
          "onBoardingSubTitle3":
              "Kami akan tunjukkan waktu solat, tarikh, dan peringatan dalam bahasa pilihan anda.",

          // -- Authentication Forms
          "firstName": "Nama Pertama",
          "lastName": "Nama Akhir",
          "email": "E-Mel",
          "password": "Kata Laluan",
          "newPassword": "Kata Laluan Baru",
          "username": "Nama Pengguna",
          "phoneNo": "Nombor Telefon",
          "rememberMe": "Ingat Saya",
          "forgetPassword": "Lupa Kata Laluan?",
          "signIn": "Log Masuk",
          "createAccount": "Buat Akaun",
          "orSignInWith": "atau log masuk dengan",
          "orSignUpWith": "atau daftar dengan",
          "iAgreeTo": "Saya setuju dengan",
          "privacyPolicy": "Dasar Privasi",
          "termsOfUse": "Terma Penggunaan",
          "verificationCode": "Kod Pengesahan",
          "resendEmail": "Hantar Semula E-mel",
          "resendEmailIn": "Hantar semula e-mel dalam",
        },
        "id_ID": {
          // -- GLOBAL Texts
          "and": "dan",
          "skip": "Lewati dulu",
          "done": "Selesai",
          "submit": "Kirim",
          "appName": "T-Store",
          "tContinue": "Lanjutkan",
          "tSelect": "Pilih",
          "tSuccess": "Berhasil",
          "tError": "Kesalahan",
          "tWarning": "Peringatan",
          "tComingSoon": "Segera Hadir",

          "practiseSelect": "Pilih Mazhab Anda",
          "sunni": "Sunni",
          "hanafi": "Hanafi",
          "shafi": "Syafi'i",
          "maliki": "Maliki",
          "hanbali": "Hanbali",
          "shia": "Syiah",
          "preferNotToSay": "Pilih untuk tidak menyebutkan",

          "languageSelect": "Pilih Bahasa Anda",

          // -- Button texts
          "onBoardingButtonTitle1": "Aktifkan izin Lokasi",
          "onBoardingButtonTitle2": "Lanjutkan",
          "onBoardingButtonTitle3": "Lanjutkan",

          // -- OnBoarding Texts
          "onBoardingTitle1": "Biarkan kami membimbing momen Anda.",
          "onBoardingTitle2": "Bantu kami mempersonalisasi pengalaman Anda.",
          "onBoardingTitle3": "Bantu kami mempersonalisasi pengalaman Anda.",

          "onBoardingSubTitle1":
              "Lokasi Anda membantu kami menyajikan momen ibadah Anda.",
          "onBoardingSubTitle2":
              "Pilih mazhab agar waktu shalat sesuai dengan praktik Anda.",
          "onBoardingSubTitle3":
              "Kami akan menampilkan waktu shalat, tanggal, dan pengingat dalam bahasa pilihan Anda.",

          // -- Authentication Forms
          "firstName": "Nama Depan",
          "lastName": "Nama Belakang",
          "email": "E-Mail",
          "password": "Kata Sandi",
          "newPassword": "New Password",
          "username": "Username",
          "phoneNo": "Phone Number",
          "rememberMe": "Remember Me",
          "forgetPassword": "Forget Password?",
          "signIn": "Masuk",
          "createAccount": "Buat Account",
          "orSignInWith": "or sign in with",
          "orSignUpWith": "or sign up with",
          "iAgreeTo": "I agree to",
          "privacyPolicy": "Privacy Policy",
          "termsOfUse": "Terms of use",
          "verificationCode": "verificationCode",
          "resendEmail": "Resend Email",
          "resendEmailIn": "Resend email in",

          // --More Screen
          "loginRequiredMessage":
              "You need to log in or sign up to update your profile.",
          "changePassword": "Change password",
          "notifications": "Notifikasi",
          "blogs": "Blogs",
          "about": "Tentang",
          "feedbackSuggestions": "Feedback & Suggestions",
          "deleteAccount": "Hapus Akun",
          "signOut": "Keluar",
          "guestUser": "Pengguna Tamu",
          "editProfile": "Edit Profil",
          "loginRegister": "Login / Register",

          // --Edit Profile Screen
          "editProfileTitle": "Edit Profil",
          "chooseFromGallery": "Pilih from Gallery",
          "takePhoto": "Take Photo",
          "validationErrorTitle": "Validation Error",
          "nameEmptyError": "Name cannot be empty",
          "nameLabel": "Nama",
          "saveButton": "Simpan",

          // --Change Password Screen
          "changePasswordTitle": "Ubah Kata Sandi",
          "currentPassword": "Current Password",
          "confirmNewPassword": "Confirm New Password",
          "passwordHelperText":
              "At least 8 characters with uppercase, lowercase & number",
          "newPasswordSameError":
              "New password must be different from old password",
          "changePasswordButton": "Ubah Kata Sandi",
          "changePasswordInfo":
              "After changing your password, you will be redirected to the login screen to sign in with your new password.",

          // --Month calendar popup
          "cannotSelectPastDates": "Cannot pilih past dates",
          "ok": "OK",

          // --Create Event Screen
          "createEventYear": "1447",
          "eventTab": "Acara",
          "reminderTab": "Pengingat",
          "eventTitle": "Judul Acara",
          "reminderTitle": "Judul Pengingat",
          "eventType": "Jenis Acara",
          "reminderType": "Pengingat Jenis",
          "eventDate": "Acara Tanggal",
          "reminderDate": "Pengingat Tanggal",
          "eventTime": "Waktu Acara",
          "reminderTime": "Waktu Pengingat",
          "eventLocation": "Acara Location",
          "eventLocationHint": "Video Conference or Location",
          "repeat": "Repeat",
          "allDay": "Sehari penuh",
          "alert": "Alert",
          "tag": "Tag",
          "notes": "Notes",
          "selectDate": "Pilih date",
          "selectTime": "Pilih time",
          "endRecurring": "End Recurring",
          "startDate": "Start Tanggal",
          "endDate": "End Tanggal",
          "addButton": "Tambah",
          "pleaseSelectDate": "Harap pilih a date",
          "pleaseSelectTime": "Harap pilih a time",
          "pleaseSelectEventType": "Harap pilih an event type",
          "pleaseSelectReminderType": "Harap pilih a Pengingat type",
          "selectRepeatType": "Pilih Repeat Jenis",
          "pleaseSelectRecurringEndDate": "Harap pilih recurring end date",
          "pleaseSelectStartDate": "Harap pilih a Start date",
          "pleaseSelectEndDate": "Harap Pilih a End date",
          "pleaseSelectEndDateReminder": "Harap pilih end date",
          "pleaseEnterEventTitle": "Harap masukkan event title",
          "pleaseEnterReminderTitle": "Harap masukkan reminder title",
          "loginBannerMessage":
              "To save your events and sync them across devices, you'll need to sign up.",
          "loginBannerButton": "Bismillah, mari begin",

          // --Edit Event Screen
          "editReminder": "Edit Pengingat",
          "editEvent": "Edit Acara",
          "selectType": "Pilih Jenis",
          "selectAlertType": "Pilih Alert Jenis",
          "updateReminder": "Perbarui Pengingat",
          "updateEvent": "Perbarui Acara",

          // --Calendar Settings Screen
          "calendarTitle": "Kalender",
          "signInPrompt": "Masuk",
          "syncCalendarSettingsHint": "(to sync your Calendar Settings)",
          "calendarPreferences": "Preferensi Kalender",
          "muslimHolidays": "Hari Raya Islam",
          "awarenessSpiritual": "Kepedulian & Spiritual",
          "communityCulturalObservance": "Komunitas & Budaya",
          "ursLocalSaintsCommemorations": "Urs / Peringatan Wali Lokal",
          "calendarSettings": "Pengaturan Kalender",
          "calendarCorrection": "Calendar Correction",

          // --Compact calendar
          "noAllDayEvents": "No all-hari events or reminders",
          "untitledEvent": "Untitled Acara",
          "untitledReminder": "Untitled Pengingat",
          "reminderSuffix": "(Pengingat)",
          "untitled": "Untitled",

          // --Event details screen
          "deleteReminderTitle": "Hapus Pengingat",
          "deleteEventTitle": "Hapus Acara",
          "deleteReminderMessage":
              "Are you sure you want to delete this reminder? This action cannot be undone.",
          "deleteEventMessage":
              "Are you sure you want to delete this event? This action cannot be undone.",
          "confirmDelete": "Yes, Hapus ",
          "deleteError": "Kesalahan",
          "unableToDelete": "Unable to delete {type} at this time",
          "searchTitle": "Cari acara",
          "searchSubtitle":
              "Ketik di bilah pencarian untuk menemukan acara, pengingat, dan lainnya",
          "noResultsTitle": "Tidak ada hasil",
          "noResultsSubtitle":
              "Tidak ada acara atau pengingat yang cocok dengan",
          "event": "Acara",
          "reminderDetails": "Pengingat Details",
          "eventDetails": "Acara Details",
          "edit": "Edit",
          "share": "Share",
          "delete": "Hapus",
          "hijriBasedEvent": "Hijri based event",
          "generalReminder": "Pengingat Umum",
          "islamicEvent": "Islamic Acara",
          "generalEvent": "Acara Umum",
          "islamicCalendar": "Islamic Calendar",
          "dayOrdinal": "Hari of"
        },
      };
}
