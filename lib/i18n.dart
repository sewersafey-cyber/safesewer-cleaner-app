// All words shown or spoken in the app. en = English, hi = Hindi, mr = Marathi.
// NOTE: Hindi and Marathi were machine-written. A native speaker must check
// them before the demo video.

class Lang {
  final String code, label, ttsCode;
  const Lang(this.code, this.label, this.ttsCode);
}

const langs = [
  Lang('en', 'English', 'en-IN'),
  Lang('hi', 'हिंदी', 'hi-IN'),
  Lang('mr', 'मराठी', 'mr-IN'),
];

/// Fixed safety ending required by the data contract. Shown and spoken on every alert.
const _neverSafe = {
  'en': 'Do not go down. Follow your supervisor.',
  'hi': 'नीचे न जाएँ। अपने सुपरवाइज़र के निर्देश मानें।',
  'mr': 'खाली जाऊ नका. तुमच्या सुपरवायझरच्या सूचना पाळा.',
};

const Map<String, Map<String, String>> _s = {
  'hello': {'en': 'Namaste', 'hi': 'नमस्ते', 'mr': 'नमस्कार'},
  'myManholes': {'en': 'My manholes', 'hi': 'मेरे मैनहोल', 'mr': 'माझे मॅनहोल'},
  'myTasks': {'en': 'My tasks', 'hi': 'मेरे काम', 'mr': 'माझी कामे'},
  'alerts': {'en': 'Alerts', 'hi': 'चेतावनियाँ', 'mr': 'इशारे'},
  'scanQR': {
    'en': 'Scan manhole QR',
    'hi': 'मैनहोल QR स्कैन करें',
    'mr': 'मॅनहोल QR स्कॅन करा',
  },
  'safety': {'en': 'Safety rules', 'hi': 'सुरक्षा नियम', 'mr': 'सुरक्षा नियम'},
  'language': {'en': 'Language', 'hi': 'भाषा', 'mr': 'भाषा'},
  'emergency': {'en': 'EMERGENCY', 'hi': 'आपातकाल', 'mr': 'आपत्कालीन'},
  'emergencyHold': {
    'en': 'Press and hold',
    'hi': 'दबाकर रखें',
    'mr': 'दाबून ठेवा',
  },
  'emergencySent': {
    'en': 'Help request sent to supervisor',
    'hi': 'सुपरवाइज़र को मदद का संदेश भेजा गया',
    'mr': 'सुपरवायझरला मदतीचा संदेश पाठवला',
  },
  'emergencyFailed': {
    'en': 'Could not reach server. Call or SMS your supervisor now.',
    'hi': 'सर्वर से संपर्क नहीं हुआ। अभी सुपरवाइज़र को कॉल या SMS करें।',
    'mr': 'सर्व्हरशी संपर्क झाला नाही. आत्ताच सुपरवायझरला कॉल किंवा SMS करा.',
  },
  'emergencySending': {
    'en': 'Sending help request...',
    'hi': 'मदद का संदेश भेजा जा रहा है...',
    'mr': 'मदतीचा संदेश पाठवत आहे...',
  },
  'emergencySms': {
    'en': 'SAFESEWER EMERGENCY. Worker needs help.',
    'hi': 'SAFESEWER आपातकाल। कर्मचारी को मदद चाहिए।',
    'mr': 'SAFESEWER आपत्कालीन. कामगाराला मदत हवी आहे.',
  },
  'callSupervisor': {
    'en': 'Call supervisor',
    'hi': 'सुपरवाइज़र को कॉल करें',
    'mr': 'सुपरवायझरला कॉल करा',
  },
  'smsSupervisor': {
    'en': 'SMS supervisor',
    'hi': 'सुपरवाइज़र को SMS भेजें',
    'mr': 'सुपरवायझरला SMS पाठवा',
  },
  'moveAway': {
    'en': 'If inside, come out now. Do not go down.',
    'hi': 'अंदर हैं तो तुरंत बाहर आएँ। नीचे न जाएँ।',
    'mr': 'आत असाल तर लगेच बाहेर या. खाली जाऊ नका.',
  },
  'listen': {'en': 'Listen', 'hi': 'सुनें', 'mr': 'ऐका'},
  'understood': {'en': 'I understand', 'hi': 'समझ लिया', 'mr': 'मला समजले'},
  'accept': {
    'en': 'Accept task',
    'hi': 'काम स्वीकार करें',
    'mr': 'काम स्वीकारा',
  },
  'markDone': {
    'en': 'Work finished',
    'hi': 'काम पूरा हुआ',
    'mr': 'काम पूर्ण झाले',
  },
  'checkedIn': {
    'en': 'Arrival recorded',
    'hi': 'पहुँच दर्ज हो गई',
    'mr': 'पोहोचल्याची नोंद झाली',
  },
  'checkinNote': {
    'en': 'Check-in only records that you arrived. It does NOT mean it is safe to enter.',
    'hi': 'चेक-इन सिर्फ आपकी पहुँच दर्ज करता है। इसका मतलब यह नहीं कि अंदर जाना सुरक्षित है।',
    'mr': 'चेक-इन फक्त तुम्ही पोहोचल्याची नोंद करते. याचा अर्थ आत जाणे सुरक्षित आहे असा नाही.',
  },
  'scanFirst': {
    'en': 'Scan the QR at this manhole',
    'hi': 'इस मैनहोल का QR स्कैन करें',
    'mr': 'या मॅनहोलचा QR स्कॅन करा',
  },
  'wrongManhole': {
    'en': 'This QR is for a different manhole',
    'hi': 'यह QR दूसरे मैनहोल का है',
    'mr': 'हा QR दुसऱ्या मॅनहोलचा आहे',
  },
  'badQR': {
    'en': 'Not a SafeSewer QR code',
    'hi': 'यह SafeSewer QR नहीं है',
    'mr': 'हा SafeSewer QR नाही',
  },
  'demoPick': {
    'en': 'Demo without camera: tap a manhole',
    'hi': 'बिना कैमरा डेमो: मैनहोल चुनें',
    'mr': 'कॅमेराशिवाय डेमो: मॅनहोल निवडा',
  },
  'noAlerts': {
    'en': 'No open alerts',
    'hi': 'कोई खुली चेतावनी नहीं',
    'mr': 'कोणताही खुला इशारा नाही',
  },
  'noTasks': {'en': 'No tasks', 'hi': 'कोई काम नहीं', 'mr': 'कोणतेही काम नाही'},
  'simulated': {
    'en': 'SIMULATED DATA',
    'hi': 'SIMULATED डेमो डेटा',
    'mr': 'SIMULATED डेमो डेटा',
  },
  'waking': {
    'en': 'Waking the server. This can take up to 1 minute.',
    'hi': 'सर्वर चालू हो रहा है। 1 मिनट तक लग सकता है।',
    'mr': 'सर्व्हर सुरू होत आहे. 1 मिनिटापर्यंत लागू शकतो.',
  },
  'offline': {
    'en': 'No connection. Showing last data.',
    'hi': 'कनेक्शन नहीं। पुराना डेटा दिख रहा है।',
    'mr': 'कनेक्शन नाही. जुनी माहिती दिसत आहे.',
  },
  'due': {'en': 'Due', 'hi': 'समय', 'mr': 'वेळ'},
  'alertsHere': {
    'en': 'Alerts at this manhole',
    'hi': 'इस मैनहोल की चेतावनियाँ',
    'mr': 'या मॅनहोलचे इशारे',
  },
  'noVoice': {
    'en': 'This phone has no voice for this language. Install it in phone Settings > Text-to-speech.',
    'hi': 'इस फ़ोन में इस भाषा की आवाज़ नहीं है। सेटिंग्स > टेक्स्ट-टू-स्पीच में जोड़ें।',
    'mr': 'या फोनमध्ये या भाषेचा आवाज नाही. सेटिंग्स > टेक्स्ट-टू-स्पीचमध्ये जोडा.',
  },
  'demoControls': {
    'en': 'Demo controls (simulator)',
    'hi': 'डेमो नियंत्रण (सिम्युलेटर)',
    'mr': 'डेमो नियंत्रण (सिम्युलेटर)',
  },

  // ---- v2 design ----
  'appTag': {'en': 'Worker app', 'hi': 'कर्मचारी ऐप', 'mr': 'कामगार ॲप'},
  'chooseLanguage': {
    'en': 'Choose language',
    'hi': 'भाषा चुनें',
    'mr': 'भाषा निवडा',
  },
  'mobileNumber': {
    'en': 'Mobile number',
    'hi': 'मोबाइल नंबर',
    'mr': 'मोबाइल नंबर',
  },
  'continue': {'en': 'Continue', 'hi': 'आगे बढ़ें', 'mr': 'पुढे चला'},
  'forgotPin': {
    'en': 'Forgot password? Ask your supervisor.',
    'hi': 'पासवर्ड भूल गए? सुपरवाइज़र से पूछें।',
    'mr': 'पासवर्ड विसरलात? सुपरवायझरला विचारा.',
  },
  'enterPin': {
    'en': 'Enter your 4-digit password',
    'hi': 'अपना 4 अंकों का पासवर्ड डालें',
    'mr': 'तुमचा 4 अंकी पासवर्ड टाका',
  },
  'pinHint': {
    'en': 'Added by your supervisor? First password is 1234, unless they gave you another. New? Go back and tap Sign up.',
    'hi': 'सुपरवाइज़र ने जोड़ा? पहला पासवर्ड 1234 है, जब तक उन्होंने दूसरा न दिया हो। नए हैं? वापस जाकर साइन अप दबाएँ।',
    'mr': 'सुपरवायझरने जोडले? पहिला पासवर्ड 1234 आहे, त्यांनी दुसरा दिला नसेल तर. नवीन आहात? मागे जाऊन साइन अप दाबा.',
  },

  'signUp': {'en': 'Sign up', 'hi': 'साइन अप', 'mr': 'साइन अप'},
  'newHere': {
    'en': 'New cleaner? Sign up',
    'hi': 'नए सफ़ाईकर्मी? साइन अप करें',
    'mr': 'नवीन सफाई कामगार? साइन अप करा',
  },
  'signUpSub': {
    'en':
        'Make your account. Next time, sign in with this number and password.',
    'hi': 'अपना खाता बनाएँ। अगली बार इसी नंबर और पासवर्ड से साइन इन करें।',
    'mr': 'तुमचे खाते बनवा. पुढच्या वेळी याच नंबर आणि पासवर्डने साइन इन करा.',
  },
  'yourName': {'en': 'Your name', 'hi': 'आपका नाम', 'mr': 'तुमचे नाव'},
  'setPassword': {
    'en': 'Choose a 4-digit password',
    'hi': '4 अंकों का पासवर्ड चुनें',
    'mr': '4 अंकी पासवर्ड निवडा',
  },
  'repeatPassword': {
    'en': 'Type the password again',
    'hi': 'पासवर्ड फिर से लिखें',
    'mr': 'पासवर्ड पुन्हा टाका',
  },
  'pinMismatch': {
    'en': 'The two passwords are not the same',
    'hi': 'दोनों पासवर्ड एक जैसे नहीं हैं',
    'mr': 'दोन्ही पासवर्ड सारखे नाहीत',
  },
  'supervisorNumber': {
    'en': 'Supervisor\'s number (for SOS)',
    'hi': 'सुपरवाइज़र का नंबर (SOS के लिए)',
    'mr': 'सुपरवायझरचा नंबर (SOS साठी)',
  },
  'optional': {'en': 'optional', 'hi': 'वैकल्पिक', 'mr': 'ऐच्छिक'},
  'createAccount': {
    'en': 'Create account',
    'hi': 'खाता बनाएँ',
    'mr': 'खाते बनवा',
  },
  'phoneTaken': {
    'en': 'This number already has an account. Go back and sign in.',
    'hi': 'इस नंबर का खाता पहले से है। वापस जाकर साइन इन करें।',
    'mr': 'या नंबरचे खाते आधीच आहे. मागे जाऊन साइन इन करा.',
  },
  'tooMany': {
    'en': 'Too many tries. Wait a few minutes and try again.',
    'hi': 'बहुत बार कोशिश हुई। कुछ मिनट रुककर फिर करें।',
    'mr': 'खूप वेळा प्रयत्न झाले. काही मिनिटे थांबून पुन्हा करा.',
  },
  'blocked': {
    'en': 'This account is blocked. Ask your supervisor.',
    'hi': 'यह खाता बंद है। सुपरवाइज़र से पूछें।',
    'mr': 'हे खाते बंद आहे. सुपरवायझरला विचारा.',
  },
  'signIn': {'en': 'Sign in', 'hi': 'साइन इन', 'mr': 'साइन इन'},
  'wrongPin': {
    'en': 'Wrong number or password. Try again.',
    'hi': 'नंबर या पासवर्ड गलत है। फिर से कोशिश करें।',
    'mr': 'नंबर किंवा पासवर्ड चुकीचा आहे. पुन्हा प्रयत्न करा.',
  },
  'enterPhone': {
    'en': 'Enter your 10-digit mobile number',
    'hi': '10 अंकों का मोबाइल नंबर डालें',
    'mr': '10 अंकी मोबाइल नंबर टाका',
  },
  'safetyFirst': {
    'en': 'Your safety comes first. This app never says it is safe to enter.',
    'hi':
        'आपकी सुरक्षा सबसे पहले। यह ऐप कभी नहीं कहता कि अंदर जाना सुरक्षित है।',
    'mr': 'तुमची सुरक्षा सर्वात आधी. हे ॲप कधीच आत जाणे सुरक्षित आहे असे सांगत नाही.',
  },
  'demoLogin': {
    'en': 'Demo login: 98765 43210, password 1234',
    'hi': 'डेमो लॉगिन: 98765 43210, पासवर्ड 1234',
    'mr': 'डेमो लॉगिन: 98765 43210, पासवर्ड 1234',
  },
  'live': {'en': 'Live', 'hi': 'लाइव', 'mr': 'लाइव्ह'},
  'nav.home': {'en': 'Home', 'hi': 'होम', 'mr': 'होम'},
  'nav.tasks': {'en': 'Tasks', 'hi': 'काम', 'mr': 'कामे'},
  'nav.alerts': {'en': 'Alerts', 'hi': 'चेतावनी', 'mr': 'इशारे'},
  'nav.me': {'en': 'Me', 'hi': 'मैं', 'mr': 'मी'},
  'banner.danger': {
    'en': 'DANGER ALERT',
    'hi': 'खतरे की चेतावनी',
    'mr': 'धोक्याचा इशारा',
  },
  'banner.warning': {'en': 'WARNING', 'hi': 'चेतावनी', 'mr': 'इशारा'},
  'seeAll': {'en': 'See all', 'hi': 'सभी देखें', 'mr': 'सर्व पहा'},
  'todo': {'en': 'To do', 'hi': 'करना है', 'mr': 'करायचे'},
  'doneTab': {'en': 'Done', 'hi': 'पूरे', 'mr': 'पूर्ण'},
  'step.accept': {'en': 'Accept', 'hi': 'स्वीकार', 'mr': 'स्वीकारा'},
  'step.scan': {'en': 'Scan QR', 'hi': 'QR स्कैन', 'mr': 'QR स्कॅन'},
  'step.finish': {'en': 'Finish', 'hi': 'पूरा', 'mr': 'पूर्ण'},
  'scanToCheckin': {
    'en': 'Scan QR to check in',
    'hi': 'QR स्कैन करके चेक-इन करें',
    'mr': 'QR स्कॅन करून चेक-इन करा',
  },
  'dangerHereWait': {
    'en': 'Danger alert here now. Wait for your supervisor.',
    'hi': 'यहाँ अभी खतरे की चेतावनी है। सुपरवाइज़र का इंतज़ार करें।',
    'mr': 'इथे आत्ता धोक्याचा इशारा आहे. सुपरवायझरची वाट पहा.',
  },
  'warnHereWait': {
    'en': 'Warning here now. Ask your supervisor first.',
    'hi': 'यहाँ अभी चेतावनी है। पहले सुपरवाइज़र से पूछें।',
    'mr': 'इथे आत्ता इशारा आहे. आधी सुपरवायझरला विचारा.',
  },
  'emergencyTitle': {
    'en': 'Emergency help',
    'hi': 'आपातकालीन मदद',
    'mr': 'आपत्कालीन मदत',
  },
  'sosHelp': {
    'en': 'Press and hold the button for 2 seconds. Your supervisor gets your location.',
    'hi': 'बटन को 2 सेकंड दबाकर रखें। सुपरवाइज़र को आपकी लोकेशन मिलेगी।',
    'mr': 'बटण 2 सेकंद दाबून ठेवा. सुपरवायझरला तुमचे ठिकाण मिळेल.',
  },
  'hold': {'en': 'HOLD', 'hi': 'दबाए रखें', 'mr': 'दाबून ठेवा'},
  'orContact': {
    'en': 'Or contact directly',
    'hi': 'या सीधे संपर्क करें',
    'mr': 'किंवा थेट संपर्क करा',
  },
  'callSub': {
    'en': 'Works without internet',
    'hi': 'बिना इंटरनेट के चलता है',
    'mr': 'इंटरनेटशिवाय चालते',
  },
  'smsSub': {
    'en': 'Sends your name and ID',
    'hi': 'आपका नाम और ID भेजता है',
    'mr': 'तुमचे नाव आणि ID पाठवते',
  },
  'listenAgain': {
    'en': 'Listen again',
    'hi': 'फिर से सुनें',
    'mr': 'पुन्हा ऐका',
  },
  'logout': {'en': 'Log out', 'hi': 'लॉग आउट', 'mr': 'लॉग आउट'},
  'supervisor': {'en': 'Supervisor', 'hi': 'सुपरवाइज़र', 'mr': 'सुपरवायझर'},
  'today': {'en': 'Today', 'hi': 'आज', 'mr': 'आज'},
  'tomorrow': {'en': 'Tomorrow', 'hi': 'कल', 'mr': 'उद्या'},
  'workerId': {'en': 'Worker ID', 'hi': 'कर्मचारी ID', 'mr': 'कामगार ID'},
  'allClear': {
    'en': 'No open alerts right now',
    'hi': 'अभी कोई खुली चेतावनी नहीं',
    'mr': 'आत्ता कोणताही खुला इशारा नाही',
  },
  'askSupervisor': {
    'en': 'You cannot clear this alert here. Ask your supervisor.',
    'hi': 'आप यह अलर्ट यहाँ बंद नहीं कर सकते। अपने सुपरवाइज़र से पूछें।',
    'mr': 'तुम्ही हा अलर्ट येथे बंद करू शकत नाही. तुमच्या सुपरवायझरला विचारा.',
  },
  'seen': {'en': 'Seen', 'hi': 'देख लिया', 'mr': 'पाहिले'},
  'checkedInAt': {'en': 'Arrived', 'hi': 'पहुँचे', 'mr': 'पोहोचलो'},

  // Status. GREEN never says "safe".
  'status.green': {
    'en': 'No sensor alert',
    'hi': 'सेंसर चेतावनी नहीं',
    'mr': 'सेन्सर इशारा नाही',
  },
  'status.green.sub': {
    'en': 'This is NOT permission to go down. Ask your supervisor.',
    'hi': 'यह नीचे जाने की अनुमति नहीं है। अपने सुपरवाइज़र से पूछें।',
    'mr': 'ही खाली जाण्याची परवानगी नाही. तुमच्या सुपरवायझरला विचारा.',
  },
  'status.amber': {'en': 'WARNING', 'hi': 'चेतावनी', 'mr': 'इशारा'},
  'status.red': {'en': 'DANGER', 'hi': 'खतरा', 'mr': 'धोका'},
  'status.grey': {
    'en': 'No data from sensor',
    'hi': 'सेंसर से डेटा नहीं',
    'mr': 'सेन्सरकडून माहिती नाही',
  },

  'level.danger': {'en': 'DANGER', 'hi': 'खतरा', 'mr': 'धोका'},
  'level.warning': {'en': 'WARNING', 'hi': 'चेतावनी', 'mr': 'इशारा'},
  'level.info': {'en': 'Notice', 'hi': 'सूचना', 'mr': 'सूचना'},

  'type.gas_rise': {
    'en': 'Gas level rising',
    'hi': 'गैस बढ़ रही है',
    'mr': 'गॅस वाढत आहे',
  },
  'type.gas_sensor_saturated': {
    'en': 'Gas sensor at maximum: very high gas or sensor fault',
    'hi': 'गैस सेंसर अधिकतम पर: बहुत ज़्यादा गैस या सेंसर खराब',
    'mr': 'गॅस सेन्सर कमाल पातळीवर: खूप जास्त गॅस किंवा सेन्सर बिघाड',
  },
  'type.water_rise': {
    'en': 'Water level rising',
    'hi': 'पानी बढ़ रहा है',
    'mr': 'पाणी वाढत आहे',
  },
  'type.water_stagnant': {
    'en': 'Water is not draining',
    'hi': 'पानी नहीं निकल रहा',
    'mr': 'पाण्याचा निचरा होत नाही',
  },
  'type.gas_and_stagnant': {
    'en': 'Gas rising and water stuck',
    'hi': 'गैस बढ़ रही है और पानी रुका है',
    'mr': 'गॅस वाढत आहे आणि पाणी साचले आहे',
  },
  // Site visit ("down there" card). Never says safe or "you can go down".
  'downThere': {'en': 'Down there now', 'hi': 'अभी नीचे', 'mr': 'आत्ता खाली'},
  'dt.normal': {'en': 'Normal', 'hi': 'सामान्य', 'mr': 'सामान्य'},
  'dt.normal.do': {
    'en': 'No sensor alert. Ask your supervisor before going down.',
    'hi': 'सेंसर चेतावनी नहीं। नीचे जाने से पहले सुपरवाइज़र से पूछें।',
    'mr': 'सेन्सर इशारा नाही. खाली जाण्याआधी सुपरवायझरला विचारा.',
  },
  'dt.gas': {'en': 'GAS HIGH', 'hi': 'गैस ज़्यादा', 'mr': 'गॅस जास्त'},
  'dt.gas.do': {
    'en': 'If inside, COME OUT NOW. Do not go down. Keep the lid open.',
    'hi': 'अंदर हैं तो तुरंत बाहर आएँ। नीचे न जाएँ। ढक्कन खुला रखें।',
    'mr': 'आत असाल तर लगेच बाहेर या. खाली जाऊ नका. झाकण उघडे ठेवा.',
  },
  'dt.water': {'en': 'WATER HIGH', 'hi': 'पानी ज़्यादा', 'mr': 'पाणी जास्त'},
  'dt.water.do': {
    'en':
        'If inside, COME OUT NOW. Do not go down. Wait for the water to drain.',
    'hi': 'अंदर हैं तो तुरंत बाहर आएँ। नीचे न जाएँ। पानी उतरने तक रुकें।',
    'mr': 'आत असाल तर लगेच बाहेर या. खाली जाऊ नका. पाणी ओसरेपर्यंत थांबा.',
  },
  'dt.alert': {
    'en': 'SENSOR ALERT',
    'hi': 'सेंसर चेतावनी',
    'mr': 'सेन्सर इशारा',
  },
  'dt.alert.do': {
    'en': 'If inside, COME OUT NOW. Do not go down. Keep the lid open.',
    'hi': 'अंदर हैं तो तुरंत बाहर आएँ। नीचे न जाएँ। ढक्कन खुला रखें।',
    'mr': 'आत असाल तर लगेच बाहेर या. खाली जाऊ नका. झाकण उघडे ठेवा.',
  },
  'dt.offline': {
    'en': 'NO SENSOR DATA',
    'hi': 'सेंसर डेटा नहीं',
    'mr': 'सेन्सर माहिती नाही',
  },
  'dt.offline.do': {
    'en': 'We cannot see inside. If inside, come out. Call your supervisor.',
    'hi': 'अंदर का हाल नहीं दिख रहा। अंदर हैं तो बाहर आएँ। सुपरवाइज़र को फ़ोन करें।',
    'mr': 'आतली स्थिती दिसत नाही. आत असाल तर बाहेर या. सुपरवायझरला फोन करा.',
  },
  'dt.nonet': {'en': 'NO INTERNET', 'hi': 'इंटरनेट नहीं', 'mr': 'इंटरनेट नाही'},
  'dt.nonet.do': {
    'en': 'Cannot see the readings now. If inside, come out. Call your supervisor.',
    'hi': 'अभी रीडिंग नहीं दिख रही। अंदर हैं तो बाहर आएँ। सुपरवाइज़र को फ़ोन करें।',
    'mr': 'आत्ता रीडिंग दिसत नाही. आत असाल तर बाहेर या. सुपरवायझरला फोन करा.',
  },
  'sensorReading': {
    'en': 'Sensor reading',
    'hi': 'सेंसर रीडिंग',
    'mr': 'सेन्सर रीडिंग',
  },
  'minAgo': {'en': 'min ago', 'hi': 'मिनट पहले', 'mr': 'मिनिटांपूर्वी'},
  'outSaved': {
    'en': 'Marked out on the phone. It will be sent when the internet is back.',
    'hi': 'फ़ोन में बाहर दर्ज। इंटरनेट आने पर भेजा जाएगा।',
    'mr': 'फोनमध्ये बाहेर नोंद. इंटरनेट आल्यावर पाठवले जाईल.',
  },
  'backNormal': {
    'en': 'Readings back to normal. Ask your supervisor before going down.',
    'hi': 'रीडिंग फिर सामान्य है। नीचे जाने से पहले सुपरवाइज़र से पूछें।',
    'mr': 'रीडिंग पुन्हा सामान्य आहे. खाली जाण्याआधी सुपरवायझरला विचारा.',
  },
  'voiceOff': {'en': 'Voice off', 'hi': 'आवाज़ बंद', 'mr': 'आवाज बंद'},
  'voiceOn': {'en': 'Voice on', 'hi': 'आवाज़ चालू', 'mr': 'आवाज चालू'},
  'imOut': {'en': "I'M OUT", 'hi': 'मैं बाहर हूँ', 'mr': 'मी बाहेर आलो'},
  'imOutDone': {
    'en': 'Marked out. Good work.',
    'hi': 'बाहर दर्ज हुआ। अच्छा काम।',
    'mr': 'बाहेर नोंद झाली. छान काम.',
  },
  'timeLeft': {
    'en': 'Tap I\'M OUT within',
    'hi': 'इतने समय में "मैं बाहर हूँ" दबाएँ',
    'mr': 'इतक्या वेळेत "मी बाहेर आलो" दाबा',
  },
  'overdue': {
    'en': 'Time is up. Tap I\'M OUT now, or your supervisor will be called.',
    'hi':
        'समय खत्म। अभी "मैं बाहर हूँ" दबाएँ, वरना सुपरवाइज़र को बुलाया जाएगा।',
    'mr':
        'वेळ संपली. आत्ता "मी बाहेर आलो" दाबा, नाहीतर सुपरवायझरला कळवले जाईल.',
  },
  'savedOffline': {
    'en': 'No internet. Check-in saved on the phone. It will be sent when the internet is back.',
    'hi': 'इंटरनेट नहीं। चेक-इन फ़ोन में सेव है। इंटरनेट आने पर भेजा जाएगा।',
    'mr': 'इंटरनेट नाही. चेक-इन फोनमध्ये जतन. इंटरनेट आल्यावर पाठवले जाईल.',
  },
  'notSent': {
    'en': 'Not sent yet',
    'hi': 'अभी भेजा नहीं',
    'mr': 'अजून पाठवले नाही',
  },
  'noNet': {
    'en': 'Cannot reach the server. Check internet and try again.',
    'hi': 'सर्वर से जुड़ नहीं पा रहे। इंटरनेट जाँचें और फिर कोशिश करें।',
    'mr': 'सर्व्हरशी जोडता येत नाही. इंटरनेट तपासा आणि पुन्हा प्रयत्न करा.',
  },
  'type.worker_overdue': {
    'en': 'Cleaner has not come out in time',
    'hi': 'सफ़ाईकर्मी समय पर बाहर नहीं आया',
    'mr': 'सफाई कामगार वेळेत बाहेर आला नाही',
  },

  'type.device_offline': {
    'en': 'Sensor box not sending data',
    'hi': 'सेंसर बॉक्स से डेटा नहीं आ रहा',
    'mr': 'सेन्सर बॉक्समधून माहिती येत नाही',
  },
  'type.low_battery': {
    'en': 'Sensor battery low',
    'hi': 'सेंसर की बैटरी कम है',
    'mr': 'सेन्सरची बॅटरी कमी आहे',
  },

  'task.cleaning': {'en': 'Cleaning', 'hi': 'सफ़ाई', 'mr': 'स्वच्छता'},
  'task.device_maintenance': {
    'en': 'Sensor box repair',
    'hi': 'सेंसर बॉक्स मरम्मत',
    'mr': 'सेन्सर बॉक्स दुरुस्ती',
  },
  'task.inspection': {
    'en': 'Inspection from outside',
    'hi': 'बाहर से निरीक्षण',
    'mr': 'बाहेरून तपासणी',
  },

  'tstatus.assigned': {'en': 'New', 'hi': 'नया', 'mr': 'नवीन'},
  'tstatus.accepted': {
    'en': 'Accepted',
    'hi': 'स्वीकार किया',
    'mr': 'स्वीकारले',
  },
  'tstatus.checked_in': {'en': 'Arrived', 'hi': 'पहुँच गए', 'mr': 'पोहोचले'},
  'tstatus.done': {'en': 'Done', 'hi': 'पूरा', 'mr': 'पूर्ण'},
};

class SafetyRule {
  /// Material icon name, mapped to an icon in the safety screen.
  final String icon;
  final Map<String, String> text;
  const SafetyRule(this.icon, this.text);
}

const safetyRules = [
  SafetyRule('block', {
    'en': 'Never enter a manhole just because the app shows no alert.',
    'hi': 'ऐप में चेतावनी न हो, तब भी इसे अंदर जाने की अनुमति न समझें।',
    'mr': 'ॲपमध्ये इशारा नसला तरी आत जाण्याची परवानगी समजू नका.',
  }),
  SafetyRule('science', {
    'en': 'Keep the lid open and wait. Go down only when your supervisor says.',
    'hi': 'ढक्कन खुला रखें और रुकें। सुपरवाइज़र कहें तभी नीचे जाएँ।',
    'mr': 'झाकण उघडे ठेवा आणि थांबा. सुपरवायझर सांगतील तेव्हाच खाली जा.',
  }),
  SafetyRule('gear', {
    'en': 'Wear safety gear: harness, breathing set, gloves, boots, helmet.',
    'hi': 'सुरक्षा उपकरण पहनें: हार्नेस, श्वास उपकरण, दस्ताने, जूते, हेलमेट।',
    'mr': 'सुरक्षा साधने घाला: हार्नेस, श्वसन संच, हातमोजे, बूट, हेल्मेट.',
  }),
  SafetyRule('group', {
    'en': 'Never work alone. One person stays outside and watches.',
    'hi': 'कभी अकेले काम न करें। एक व्यक्ति बाहर रहकर निगरानी करे।',
    'mr': 'कधीही एकटे काम करू नका. एक व्यक्ती बाहेर थांबून लक्ष ठेवेल.',
  }),
  SafetyRule('run', {
    'en': 'Gas smell, dizziness or alarm: get out and move away at once.',
    'hi': 'गैस की गंध, चक्कर या अलार्म हो तो तुरंत बाहर निकलें और दूर हटें।',
    'mr': 'गॅसचा वास, चक्कर किंवा अलार्म आल्यास लगेच बाहेर या आणि दूर व्हा.',
  }),
  SafetyRule('sos', {
    'en': 'Use the red EMERGENCY button to call for help.',
    'hi': 'मदद के लिए लाल आपातकाल बटन दबाएँ।',
    'mr': 'मदतीसाठी लाल आपत्कालीन बटण दाबा.',
  }),
];

String tr(String key, String lang) => _s[key]?[lang] ?? _s[key]?['en'] ?? key;

String neverSafe(String lang) => _neverSafe[lang] ?? _neverSafe['en']!;
