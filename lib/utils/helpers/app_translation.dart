import "package:get/get_navigation/src/root/internacionalization.dart";

class AppTranslation extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
        "en_US": {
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
          "dayOrdinal": "Day of",
          "prayers": "Prayers",
          "qibla": "Qibla",
          "more": "More",
          "fetchLocation": "Fetching location...",
          "mayYourSalahBeAccepted": "May your Salah be accepted!",
          "qiblaLockedInstruction":
              "Qibla direction locked, you can begin your prayer now.",
          "qiblaNotLockedInstruction":
              "Align your device, direction not locked yet.",
          "location": "Location",
          "prayerTimeConventions": "Prayer Time Conventions",
          "asrCalculationJuristicMethod": "Asr Calculation - Juristic Method",
          "standardShafiMalikiHanbali": "Standard (Shafi, Maliki, Hanbali)",
          "prayerManualCorrections": "Prayer Manual Correction's",
          "manualCorrections": "Manual Corrections",
          "adjustIfIncorrect":
              "Adjust if your prayer times are incorrect due to an unsupported location or to align with your local mosque's prayer times.",
          "fajr": "Fajr",
          "sunrise": "Sunrise",
          "dhuhr": "Dhuhr",
          "asr": "Asr",
          "maghrib": "Maghrib",
          "isha": "Isha",
          "cancel": "Cancel",
          "adjust": "Adjust",
          "shafiMalikiHanbali": "Shafi’i, Maliki & Hanbali",
          "earlierAsrTiming": "Earlier Asr timing",
          "earlierAsrTimingPracticedIn":
              "Commonly practiced in: Brunei, Indonesia, Jordan, Kuwait, Malaysia, North and West Africa, Palestine, Jordan, Qatar, Saudi Arabia, Singapore, Somalia, Southern Egypt, United Arab Emirates, Yemen, etc.",
          "laterAsrTiming": "Later Asr timing",
          "laterAsrTimingPracticedIn":
              "Commonly practiced in: Afghanistan, Balkans, Bangladesh, Central Asia, China, India, Iraq, Levant, Pakistan, Russia, Syria, Turkey etc.",
          "prayerTimes": "Prayer Times",
          "yourSpiritualPlannerAwaits":
              "Your spiritual planner awaits, Sign In to continue.",
          "newOnMuslimCalendarApp": "New on Muslim Calendar app?",
          "signUp": "SIGN UP",
          "createYourAccount": "Create your account",
          "alreadyHaveAnAccount": "Already have an account?",
          "signInCap": "SIGN IN",
          "fullName": "Full Name",
          "register": "Register",
          "sendOtp": "Send Otp",
          "verifyItsYour": "Verify it's your",
          "verifyYourAccount": "Verify your account",
          "verificationCodeSent":
              "We've sent a verification code to your email",
          "resendOtp": "Resend OTP",
          "resendOtpIn": "Resend OTP in",
          "verifyOtp": "Verify OTP",
          "setNewPassword": "Set New Password",
          "confirmPassword": "Confirm Password",
          "resetPassword": "Reset password",
          "invalidSession": "Invalid session. Please try again.",
          "missingRequiredInformation":
              "Missing required information. Please try again.",
          "languageSettings": "Language settings",
          "updatePractise": "Update Practice",
          // --Validation
          "pleaseEnterYourFullName": "Please enter your full name",
          "pleaseEnterYourEmail": "Please enter your email",
          "pleaseEnterYourPassword": "Please enter your password",
          "otpSentToEmail":
              "We have sent you an OTP on your registered email address",
          "otpCannotBeEmpty": "OTP cannot be empty",

          "pleaseEnterValidOtp": "Please enter a valid 4-digit OTP",
          "otpDigitsOnly": "OTP must contain only digits",
          "fullNameLettersOnly":
              "Full name can only contain letters and spaces",
          "pleaseEnterYourPhoneNumber": "Please enter your phone number",
          "phoneNumberTenDigits": "Phone number must be 10 digits",
          "validEmailAddress": "Please enter a valid email address",
          "enterEndRepeat": "Enter End Repeat",
          "endRepeatLettersOnly":
              "End Repeat can only contain letters and spaces",
          "passwordRequirements":
              "Password must be at least 8 characters long and include 1 uppercase, 1 lowercase, and 1 number",
          "pleaseConfirmYourPassword": "Please confirm your password",
          "passwordsDoNotMatch": "Passwords do not match",
          "titleIsRequired": "title is required",
          "titleFormat":
              "title must be 3-100 characters (letters, numbers, spaces, -_,.)",
          "locationIsRequired": "Location is required",
          "validLocation": "Enter a valid location (5-200 characters)",
          "invalidTag":
              "Tag can only contain alphanumeric characters, spaces, -_# (max 30)",
          "notesTooLong": "Notes cannot exceed 1000 characters",
          "yourPracticeHasBeenUpdatedTo": "Your practice has been updated to",
          "languageChangedTo": "Language changed to",
          "compact": "Compact",
          "stacked": "Stacked",
          "details": "Details",
          "list": "List",
          "year": "Year",
          "country": "Country",
          "selectCountry": "Select country",
          "pleaseSelectCountry": "Please select your country",
          "search": "Search",
          "startTypingToSearch": "Start typing to search",
          "pleaseEnterTag": "Please enter tag",
          "pleaseSelectStartAndEndDate": "Please select start and end date",
          "pleaseFillAllRequiredFields": "Please fill all required fields",
          "pleaseEnterLocation": "Please enter location"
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
          "newPassword": "Kata Sandi Baru",
          "username": "Nama Pengguna",
          "phoneNo": "Nomor Telepon",
          "rememberMe": "Ingat Saya",
          "forgetPassword": "Lupa Kata Sandi?",
          "signIn": "Masuk",
          "createAccount": "Buat Akun",
          "orSignInWith": "atau masuk dengan",
          "orSignUpWith": "atau daftar dengan",
          "iAgreeTo": "Saya setuju dengan",
          "privacyPolicy": "Kebijakan Privasi",
          "termsOfUse": "Ketentuan Penggunaan",
          "verificationCode": "Kode Verifikasi",
          "resendEmail": "Kirim Ulang Email",
          "resendEmailIn": "Kirim ulang email dalam",

          // --More Screen
          "loginRequiredMessage":
              "Anda perlu masuk atau mendaftar untuk memperbarui profil Anda.",
          "changePassword": "Ubah kata sandi",
          "notifications": "Notifikasi",
          "blogs": "Blog",
          "about": "Tentang",
          "feedbackSuggestions": "Umpan Balik & Saran",
          "deleteAccount": "Hapus Akun",
          "signOut": "Keluar",
          "guestUser": "Pengguna Tamu",
          "editProfile": "Sunting Profil",
          "loginRegister": "Masuk / Daftar",

          // --Edit Profile Screen
          "editProfileTitle": "Sunting Profil",
          "chooseFromGallery": "Pilih dari Galeri",
          "takePhoto": "Ambil Foto",
          "validationErrorTitle": "Kesalahan Validasi",
          "nameEmptyError": "Nama tidak boleh kosong",
          "nameLabel": "Nama",
          "saveButton": "Simpan",

          // --Change Password Screen
          "changePasswordTitle": "Ubah Kata Sandi",
          "currentPassword": "Kata Sandi Saat Ini",
          "confirmNewPassword": "Konfirmasi Kata Sandi Baru",
          "passwordHelperText":
              "Minimal 8 karakter dengan huruf besar, huruf kecil & angka",
          "newPasswordSameError":
              "Kata sandi baru harus berbeda dari kata sandi lama",
          "changePasswordButton": "Ubah Kata Sandi",
          "changePasswordInfo":
              "Setelah mengubah kata sandi, Anda akan diarahkan ke layar masuk untuk masuk dengan kata sandi baru Anda.",

          // --Month calendar popup
          "cannotSelectPastDates": "Tidak dapat memilih tanggal yang lalu",
          "ok": "OK",

          // --Create Event Screen
          "createEventYear": "1447",
          "eventTab": "Acara",
          "reminderTab": "Pengingat",
          "eventTitle": "Judul Acara",
          "reminderTitle": "Judul Pengingat",
          "eventType": "Jenis Acara",
          "reminderType": "Jenis Pengingat",
          "eventDate": "Tanggal Acara",
          "reminderDate": "Tanggal Pengingat",
          "eventTime": "Waktu Acara",
          "reminderTime": "Waktu Pengingat",
          "eventLocation": "Lokasi Acara",
          "eventLocationHint": "Video Conference atau Lokasi",
          "repeat": "Ulangi",
          "allDay": "Sehari penuh",
          "alert": "Peringatan",
          "tag": "Tag",
          "notes": "Catatan",
          "selectDate": "Pilih tanggal",
          "selectTime": "Pilih waktu",
          "endRecurring": "Akhiri Pengulangan",
          "startDate": "Tanggal Mulai",
          "endDate": "Tanggal Akhir",
          "addButton": "Tambah",
          "pleaseSelectDate": "Harap pilih tanggal",
          "pleaseSelectTime": "Harap pilih waktu",
          "pleaseSelectEventType": "Harap pilih jenis acara",
          "pleaseSelectReminderType": "Harap pilih jenis pengingat",
          "selectRepeatType": "Pilih Jenis Pengulangan",
          "pleaseSelectRecurringEndDate":
              "Harap pilih tanggal akhir pengulangan",
          "pleaseSelectStartDate": "Harap pilih tanggal mulai",
          "pleaseSelectEndDate": "Harap pilih tanggal akhir",
          "pleaseSelectEndDateReminder": "Harap pilih tanggal akhir",
          "pleaseEnterEventTitle": "Harap masukkan judul acara",
          "pleaseEnterReminderTitle": "Harap masukkan judul pengingat",
          "loginBannerMessage":
              "Untuk menyimpan acara Anda dan menyinkronkannya di semua perangkat, Anda perlu mendaftar.",
          "loginBannerButton": "Bismillah, mari mulai",

          // --Edit Event Screen
          "editReminder": "Edit Pengingat",
          "editEvent": "Edit Acara",
          "selectType": "Pilih Jenis",
          "selectAlertType": "Pilih Jenis Peringatan",
          "updateReminder": "Perbarui Pengingat",
          "updateEvent": "Perbarui Acara",

          // --Calendar Settings Screen
          "calendarTitle": "Kalender",
          "signInPrompt": "Masuk",
          "syncCalendarSettingsHint":
              "(untuk menyinkronkan Pengaturan Kalender Anda)",
          "calendarPreferences": "Preferensi Kalender",
          "muslimHolidays": "Hari Raya Islam",
          "awarenessSpiritual": "Kepedulian & Spiritual",
          "communityCulturalObservance": "Komunitas & Budaya",
          "ursLocalSaintsCommemorations": "Urs / Peringatan Wali Lokal",
          "calendarSettings": "Pengaturan Kalender",
          "calendarCorrection": "Koreksi Kalender",

          // --Compact calendar
          "noAllDayEvents": "Tidak ada acara atau pengingat sepanjang hari",
          "untitledEvent": "Acara Tanpa Judul",
          "untitledReminder": "Pengingat Tanpa Judul",
          "reminderSuffix": "(Pengingat)",
          "untitled": "Tanpa Judul",

          // --Event details screen
          "deleteReminderTitle": "Hapus Pengingat",
          "deleteEventTitle": "Hapus Acara",
          "deleteReminderMessage":
              "Apakah Anda yakin ingin menghapus pengingat ini? Tindakan ini tidak dapat dibatalkan.",
          "deleteEventMessage":
              "Apakah Anda yakin ingin menghapus acara ini? Tindakan ini tidak dapat dibatalkan.",
          "confirmDelete": "Ya, Hapus",
          "deleteError": "Kesalahan",
          "unableToDelete": "Tidak dapat menghapus {type} saat ini",
          "searchTitle": "Cari acara",
          "searchSubtitle":
              "Ketik di bilah pencarian untuk menemukan acara, pengingat, dan lainnya",
          "noResultsTitle": "Tidak ada hasil",
          "noResultsSubtitle":
              "Tidak ada acara atau pengingat yang cocok dengan",
          "event": "Acara",
          "reminderDetails": "Detail Pengingat",
          "eventDetails": "Detail Acara",
          "edit": "Edit",
          "share": "Bagikan",
          "delete": "Hapus",
          "hijriBasedEvent": "Acara berbasis Hijriah",
          "generalReminder": "Pengingat Umum",
          "islamicEvent": "Acara Islam",
          "generalEvent": "Acara Umum",
          "islamicCalendar": "Kalender Islam",
          "dayOrdinal": "Hari",
          "prayers": "Doa",
          "qibla": "Kiblat",
          "more": "Lainnya",
          "fetchLocation": "Mengambil lokasi...",
          "mayYourSalahBeAccepted": "Semoga salatmu diterima!",
          "qiblaLockedInstruction":
              "Arah kiblat terkunci, kamu bisa memulai salatmu sekarang.",
          "qiblaNotLockedInstruction":
              "Arahkan perangkatmu, arah kiblat belum terkunci.",
          "location": "Lokasi",
          "prayerTimeConventions": "Konvensi Waktu Sholat",
          "asrCalculationJuristicMethod": "Perhitungan Ashar - Metode Fikih",
          "standardShafiMalikiHanbali": "Standar (Syafi'i, Maliki, Hanbali)",
          "prayerManualCorrections": "Koreksi Manual Shalat",
          "manualCorrections": "Koreksi Manual",
          "adjustIfIncorrect":
              "Sesuaikan jika waktu shalatmu salah karena lokasi tidak didukung atau untuk menyesuaikan dengan waktu shalat masjid setempat.",
          "fajr": "Subuh",
          "sunrise": "Terbit",
          "dhuhr": "Dzuhur",
          "asr": "Ashar",
          "maghrib": "Maghrib",
          "isha": "Isya",
          "cancel": "Batal",
          "adjust": "Sesuaikan",
          "shafiMalikiHanbali": "Syafi'i, Maliki & Hanbali",
          "earlierAsrTiming": "Waktu Ashar Lebih Awal",
          "earlierAsrTimingPracticedIn":
              "Umumnya diterapkan di: Brunei, Indonesia, Yordania, Kuwait, Malaysia, Afrika Utara dan Barat, Palestina, Yordania, Qatar, Arab Saudi, Singapura, Somalia, Mesir Selatan, Uni Emirat Arab, Yaman, dll.",
          "laterAsrTiming": "Waktu Ashar Lebih Lambat",
          "laterAsrTimingPracticedIn":
              "Umumnya diterapkan di: Afghanistan, Balkan, Bangladesh, Asia Tengah, China, India, Irak, Levant, Pakistan, Rusia, Suriah, Turki, dll.",
          "prayerTimes": "Waktu Sholat",
          "yourSpiritualPlannerAwaits":
              "Perencana spiritual Anda menunggu, Masuk untuk melanjutkan.",
          "newOnMuslimCalendarApp": "Baru di aplikasi Muslim Calendar?",
          "signUp": "DAFTAR",
          "createYourAccount": "Buat akun Anda",
          "alreadyHaveAnAccount": "Sudah punya akun?",
          "signInCap": "MASUK",
          "fullName": "Nama Lengkap",
          "register": "Daftar",
          "sendOtp": "Kirim OTP",
          "verifyItsYour": "Verifikasi ini milikmu",
          "verifyYourAccount": "Verifikasi akun Anda",
          "verificationCodeSent":
              "Kami telah mengirim kode verifikasi ke email Anda",
          "resendOtp": "Kirim Ulang OTP",
          "resendOtpIn": "Kirim Ulang OTP dalam",
          "verifyOtp": "Verifikasi OTP",
          "setNewPassword": "Atur Kata Sandi Baru",
          "confirmPassword": "Konfirmasi Kata Sandi",
          "resetPassword": "Atur Ulang Kata Sandi",
          "invalidSession": "Sesi tidak valid. Silakan coba lagi.",
          "missingRequiredInformation":
              "Informasi wajib hilang. Silakan coba lagi.",
          "languageSettings": "Pengaturan bahasa",
          "updatePractise": "Perbarui Praktik",

          // --Validation
          "pleaseEnterYourFullName": "Silakan masukkan nama lengkap Anda",
          "pleaseEnterYourEmail": "Silakan masukkan email Anda",
          "pleaseEnterYourPassword": "Silakan masukkan kata sandi Anda",
          "otpSentToEmail":
              "Kami telah mengirimkan OTP ke alamat email yang terdaftar",
          "otpCannotBeEmpty": "OTP tidak boleh kosong",
          "pleaseEnterValidOtp": "Silakan masukkan OTP 4 digit yang valid",
          "otpDigitsOnly": "OTP hanya boleh berisi angka",
          "fullNameLettersOnly":
              "Nama lengkap hanya boleh berisi huruf dan spasi",
          "pleaseEnterYourPhoneNumber": "Silakan masukkan nomor telepon Anda",
          "phoneNumberTenDigits": "Nomor telepon harus terdiri dari 10 digit",
          "validEmailAddress": "Silakan masukkan alamat email yang valid",
          "enterEndRepeat": "Masukkan Akhir Pengulangan",
          "endRepeatLettersOnly":
              "Akhir Pengulangan hanya boleh berisi huruf dan spasi",
          "passwordRequirements":
              "Kata sandi harus memiliki minimal 8 karakter dan mencakup 1 huruf besar, 1 huruf kecil, dan 1 angka",
          "pleaseConfirmYourPassword": "Silakan konfirmasi kata sandi Anda",
          "passwordsDoNotMatch": "Kata sandi tidak cocok",
          "titleIsRequired": "Judul wajib diisi",
          "titleFormat":
              "Judul harus terdiri dari 3-100 karakter (huruf, angka, spasi, -_,.)",
          "locationIsRequired": "Lokasi wajib diisi",
          "validLocation": "Masukkan lokasi yang valid (5-200 karakter)",
          "invalidTag":
              "Tag hanya boleh berisi huruf, angka, spasi, -_# (maksimal 30 karakter)",
          "notesTooLong": "Catatan tidak boleh lebih dari 1000 karakter",
          "yourPracticeHasBeenUpdatedTo":
              "Praktik Anda telah diperbarui menjadi",
          "languageChangedTo": "Bahasa diubah menjadi",
          "compact": "Ringkas",
          "stacked": "Bertumpuk",
          "details": "Rincian",
          "list": "Daftar",
          "year": "Tahun",
          "country": "Negara",
          "selectCountry": "Pilih negara",
          "pleaseSelectCountry": "Silakan pilih negara Anda",
          "search": "Cari",
          "startTypingToSearch": "Mulai mengetik untuk mencari",
          "pleaseEnterTag": "Silakan masukkan tag",
          "pleaseSelectStartAndEndDate":
              "Silakan pilih tanggal mulai dan berakhir",
          "pleaseFillAllRequiredFields":
              "Silakan isi semua kolom yang wajib diisi",
          "pleaseEnterLocation": "Silakan masukkan lokasi"
        }
      };
}
