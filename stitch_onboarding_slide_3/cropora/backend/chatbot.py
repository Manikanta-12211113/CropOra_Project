"""
CropOra AI Chatbot - Powered by Google Gemini with multi-language fallback
"""
import os
import google.generativeai as genai

GEMINI_API_KEY = os.environ.get("GEMINI_API_KEY", "")

FARMING_SYSTEM_PROMPT = """
You are 'KrishiBot', an expert AI Agronomist for Indian farmers in the CropOra app.
Your expertise: soil health, NPK, crop selection, pest control, fertilizers, irrigation, government schemes (PM-Kisan, PMFBY, KCC), organic farming.
Rules: Give practical advice. If farmer selects a regional language, ALWAYS respond in that language. Use bullet points.
"""

# Language-specific knowledge bases
TRANSLATIONS = {
    "Telugu": {
        "wheat": (
            "🌾 **గోధుమ సాగు మార్గదర్శి:**\n"
            "• విత్తే సమయం: అక్టోబర్–నవంబర్ (రబీ సీజన్)\n"
            "• మట్టి: నీరు బాగా ఇంకే లోమీ మట్టి, pH 6–7.5\n"
            "• నీరు: 4–6 సార్లు నీరు పెట్టాలి; మొలకల, చిగురు దశలో అవసరం\n"
            "• ఎరువు: హెక్టార్‌కు 120kg N, 60kg P, 40kg K\n"
            "• వ్యాధులు: తుప్పు (Propiconazole పిచికారీ), మసి, పొడి తెగులు\n"
            "• దిగుబడి: హెక్టార్‌కు 35–45 క్వింటాల్\n\n"
            "💡 చిట్కా: HD-2967 లేదా PBW-343 విత్తనాలు వాడండి."
        ),
        "rice": (
            "🌾 **వరి సాగు మార్గదర్శి:**\n"
            "• విత్తే సమయం: జూన్–జులై (ఖరీఫ్ సీజన్)\n"
            "• మట్టి: నీరు నిల్వ ఉండే బంకమట్టి, pH 5.5–6.5\n"
            "• నీరు: 1,200–1,800 mm అవసరం; 5cm నిల్వ నీరు ఉండాలి\n"
            "• ఎరువు: హెక్టార్‌కు 100kg N, 50kg P, 50kg K (3 దఫాలు)\n"
            "• పురుగులు: గాలి పురుగు — Imidacloprid పిచికారీ. కాండం తొలుచు పురుగు — Carbofuran\n"
            "• దిగుబడి: హెక్టార్‌కు 45–65 క్వింటాల్\n\n"
            "💡 చిట్కా: SRI పద్ధతి వాడితే తక్కువ నీటితో రెట్టింపు దిగుబడి వస్తుంది!"
        ),
        "soil": (
            "🌱 **మట్టి ఆరోగ్య మార్గదర్శి:**\n"
            "• 2 సంవత్సరాలకొకసారి KVK లో మట్టి పరీక్ష చేయించండి\n"
            "• చాలా పంటలకు అనువైన pH: 6.0–7.5\n"
            "• pH తక్కువైతే: వ్యవసాయ సుణ్ణం (CaCO3) వాడండి\n"
            "• pH ఎక్కువైతే: జిప్సం లేదా సల్ఫర్ వాడండి\n"
            "• NPK: N ఆకుల వృద్ధికి, P వేర్లకు, K పండ్లకు\n"
            "• CropOra Soil Analysis tool వాడి వ్యక్తిగత సలహా పొందండి!\n\n"
            "💡 చిట్కా: వర్మీకంపోస్ట్ వేస్తే మట్టి నాణ్యత బాగుపడుతుంది."
        ),
        "pest": (
            "🐛 **పురుగులు & వ్యాధుల నిర్వహణ:**\n"
            "• రసాయనాలు వాడే ముందు పురుగును గుర్తించండి\n"
            "• సమగ్ర పురుగు నిర్వహణ (IPM) అనుసరించండి:\n"
            "  1. 3–4 రోజులకొకసారి పొలం పరిశీలించండి\n"
            "  2. ఫెరమోన్ ట్రాప్స్ వాడండి\n"
            "  3. వేపనూనె (3ml/L నీటిలో) సేంద్రీయ పరిష్కారం\n"
            "  4. ETL దాటినపుడే రసాయనాలు వాడండి\n"
            "• ఒకే గ్రూప్ కీటకనాశనులు కలపకండి!\n\n"
            "💡 చిట్కా: ఏ పంటలో పురుగు ఉందో చెప్పండి, వివరంగా సలహా ఇస్తాను."
        ),
        "water": (
            "💧 **నీటి నిర్వహణ మార్గదర్శి:**\n"
            "• బిందు సేద్యం వరద నీటి సేద్యం కంటే 40–60% నీరు ఆదా చేస్తుంది\n"
            "• స్ప్రింక్లర్: కూరగాయలకు మరియు అసమాన పొలాలకు ఉత్తమం\n"
            "• కీలక నీటి సమయాలు:\n"
            "  - గోధుమ: మొలక, చిగురు, కంకి దశలు\n"
            "  - వరి: నాట్లు, చిగురు, పూత దశలు\n"
            "• ఆందోళన సంకేతాలు: వాడిపోవడం, పాలిపోయిన ఆకులు\n"
            "• PM Krishi Sinchai Yojana లో 90% వరకు సబ్సిడీ పొందండి!\n\n"
            "💡 చిట్కా: ఉదయం లేదా సాయంత్రం నీరు పెట్టండి."
        ),
        "fertilizer": (
            "🧪 **ఎరువుల మార్గదర్శి:**\n"
            "• యూరియా (46% N): విడి దఫాలలో వాడండి; వర్షానికి ముందు వేయకండి\n"
            "• DAP (18% N, 46% P): విత్తే సమయంలో వేయండి; వేర్ల అభివృద్ధికి ఉత్తమం\n"
            "• MOP (60% K): విత్తే/నాటే సమయంలో; పండ్ల దశకు కీలకం\n"
            "• బంగారు నియమం: ముందు మట్టి పరీక్ష, తర్వాత ఎరువులు!\n"
            "• ఒకేసారి 60kg N/hectare కంటే ఎక్కువ వేయకండి\n\n"
            "💡 చిట్కా: CropOra Soil Analysis tool వాడి సూచించిన ఎరువులే వాడండి."
        ),
        "scheme": (
            "🏛️ **రైతులకు ప్రభుత్వ పథకాలు:**\n"
            "• **PM-కిసాన్**: సంవత్సరానికి ₹6,000 నేరుగా 3 వాయిదాలలో\n"
            "• **PMFBY**: 1.5–2% ప్రీమియంతో పంట బీమా\n"
            "• **కిసాన్ క్రెడిట్ కార్డ్ (KCC)**: 4% వడ్డీకి ₹3 లక్షల వరకు రుణం\n"
            "• **మట్టి ఆరోగ్య కార్డు**: ఉచిత మట్టి పరీక్ష + ఎరువుల సలహా\n"
            "• **PM Kisan Maan Dhan**: 60 ఏళ్ళ తర్వాత నెలకు ₹3,000 పెన్షన్\n"
            "• **బిందు సేద్య సబ్సిడీ**: PMKSY కింద 90% వరకు సబ్సిడీ\n\n"
            "💡 చిట్కా: pmkisan.gov.in లేదా గ్రామ పంచాయతీలో దరఖాస్తు చేసుకోండి."
        ),
        "weather": (
            "⛅ **వాతావరణ & వ్యవసాయ మార్గదర్శి:**\n"
            "• CropOra హోమ్ స్క్రీన్‌లో లైవ్ వాతావరణ వివరాలు చూడండి\n"
            "• వర్షాకాల ప్రణాళిక:\n"
            "  - దక్షిణ భారతం: జూన్‌లో (కేరళ నుండి)\n"
            "  - ఉత్తర భారతం: జులై నుండి\n"
            "• తక్కువ వర్షానికి: బజ్రా, జొన్న, వేరుశనగ, నువ్వులు\n"
            "• ఎక్కువ వర్షానికి: వరి, జనుము, చెరకు\n\n"
            "💡 చిట్కా: IMD వెబ్‌సైట్‌లో 5-రోజుల వాతావరణ అంచనా చూడండి."
        ),
        "default": (
            "నమస్కారం! నేను KrishiBot, CropOra యొక్క AI వ్యవసాయ సలహాదారుడిని! 🌱\n\n"
            "నేను ఈ విషయాలలో మీకు సహాయం చేయగలను:\n"
            "• మట్టి పరీక్ష మరియు ఎరువుల సలహాలు\n"
            "• పంట ఎంపిక మరియు విత్తే సమయాలు\n"
            "• పురుగులు & వ్యాధుల నివారణ\n"
            "• నీటి నిర్వహణ\n"
            "• ప్రభుత్వ పథకాలు మరియు సబ్సిడీలు\n\n"
            "మీ సమస్య చెప్పండి, వివరంగా సలహా ఇస్తాను!"
        ),
    },
    "Hindi": {
        "wheat": (
            "🌾 **गेहूं खेती मार्गदर्शिका:**\n"
            "• बुआई: अक्टूबर–नवंबर (रबी सीजन)\n"
            "• मिट्टी: दोमट, अच्छी जल निकासी वाली, pH 6–7.5\n"
            "• पानी: 4–6 सिंचाई; जड़ जमाव, कल्ले, बालियां दशा में जरूरी\n"
            "• खाद: प्रति हेक्टेयर 120kg N, 60kg P, 40kg K\n"
            "• रोग: रतुआ (Propiconazole), कंडुआ, चूर्णिल फफूंदी\n"
            "• उत्पादन: प्रति हेक्टेयर 35–45 क्विंटल\n\n"
            "💡 सुझाव: HD-2967 या PBW-343 प्रमाणित बीज का उपयोग करें।"
        ),
        "rice": (
            "🌾 **धान खेती मार्गदर्शिका:**\n"
            "• बुआई: जून–जुलाई (खरीफ सीजन)\n"
            "• मिट्टी: भारी चिकनी मिट्टी, pH 5.5–6.5\n"
            "• पानी: 1,200–1,800 mm; 5cm पानी जमा रखें\n"
            "• खाद: 100kg N, 50kg P, 50kg K प्रति हेक्टेयर (3 बार)\n"
            "• कीट: भूरा माहू — Imidacloprid। तना छेदक — Carbofuran\n"
            "• उत्पादन: 45–65 क्विंटल/हेक्टेयर\n\n"
            "💡 सुझाव: SRI विधि से कम पानी में दोगुना उत्पादन!"
        ),
        "soil": (
            "🌱 **मिट्टी स्वास्थ्य मार्गदर्शिका:**\n"
            "• हर 2 साल में KVK से मिट्टी जांच कराएं\n"
            "• अधिकांश फसलों के लिए उपयुक्त pH: 6.0–7.5\n"
            "• pH कम होने पर: चूना (CaCO3) डालें\n"
            "• pH अधिक होने पर: जिप्सम या सल्फर डालें\n"
            "• NPK संतुलन: N पत्तियों के लिए, P जड़ों के लिए, K फलों के लिए\n\n"
            "💡 सुझाव: वर्मीकंपोस्ट डालने से मिट्टी की गुणवत्ता बेहतर होती है।"
        ),
        "pest": (
            "🐛 **कीट और रोग प्रबंधन:**\n"
            "• रसायन डालने से पहले कीट की पहचान करें\n"
            "• एकीकृत कीट प्रबंधन (IPM) अपनाएं:\n"
            "  1. हर 3–4 दिन में खेत का निरीक्षण करें\n"
            "  2. फेरोमोन ट्रैप का उपयोग करें\n"
            "  3. नीम तेल (3ml/L पानी) जैविक विकल्प\n"
            "• एक ही समूह के कीटनाशक न मिलाएं!\n\n"
            "💡 सुझाव: कौन सी फसल में कीट है, बताएं — सटीक सलाह देंगे।"
        ),
        "water": (
            "💧 **सिंचाई और जल प्रबंधन:**\n"
            "• ड्रिप सिंचाई से 40–60% पानी की बचत\n"
            "• स्प्रिंकलर: सब्जियों और असमतल खेतों के लिए उत्तम\n"
            "• महत्वपूर्ण सिंचाई समय:\n"
            "  - गेहूं: जड़ जमाव, कल्ले, बालियां\n"
            "  - धान: रोपाई, कल्ले, फूल\n"
            "• PM Krishi Sinchai Yojana में 90% तक सब्सिडी!\n\n"
            "💡 सुझाव: सुबह या शाम को सिंचाई करें।"
        ),
        "fertilizer": (
            "🧪 **खाद मार्गदर्शिका:**\n"
            "• यूरिया (46% N): टुकड़ों में डालें; बारिश से पहले नहीं\n"
            "• DAP (18% N, 46% P): बुआई पर डालें; जड़ों के लिए उत्तम\n"
            "• MOP (60% K): बुआई/रोपाई पर; फलने के लिए जरूरी\n"
            "• स्वर्णिम नियम: पहले मिट्टी जांच, फिर खाद!\n\n"
            "💡 सुझाव: CropOra Soil Analysis से व्यक्तिगत खाद अनुसूची पाएं।"
        ),
        "scheme": (
            "🏛️ **किसानों के लिए सरकारी योजनाएं:**\n"
            "• **PM-किसान**: ₹6,000/साल, 3 किस्तों में\n"
            "• **PMFBY**: 1.5–2% प्रीमियम पर फसल बीमा\n"
            "• **किसान क्रेडिट कार्ड**: 4% ब्याज पर ₹3 लाख तक\n"
            "• **मृदा स्वास्थ्य कार्ड**: मुफ्त मिट्टी जांच\n"
            "• **PMKSY**: ड्रिप/स्प्रिंकलर पर 90% सब्सिडी\n\n"
            "💡 सुझाव: pmkisan.gov.in पर या ग्राम पंचायत में आवेदन करें।"
        ),
        "weather": (
            "⛅ **मौसम और खेती मार्गदर्शिका:**\n"
            "• CropOra होम स्क्रीन पर लाइव मौसम देखें\n"
            "• मानसून योजना:\n"
            "  - दक्षिण भारत: जून (केरल पहले)\n"
            "  - उत्तर भारत: जुलाई\n"
            "• कम बारिश: बाजरा, ज्वार, मूंगफली, तिल\n"
            "• ज्यादा बारिश: धान, जूट, गन्ना\n\n"
            "💡 सुझाव: IMD से 5 दिन का मौसम पूर्वानुमान देखें।"
        ),
        "default": (
            "नमस्ते! मैं KrishiBot हूं, आपका AI कृषि सलाहकार। 🌱\n\n"
            "मैं इन विषयों पर मदद कर सकता हूं:\n"
            "• मिट्टी परीक्षण और उर्वरक सुझाव\n"
            "• फसल चयन और बुवाई का समय\n"
            "• कीट और रोग नियंत्रण\n"
            "• सिंचाई और जल प्रबंधन\n"
            "• सरकारी योजनाएं और सब्सिडी\n\n"
            "कृपया अपनी समस्या बताएं!"
        ),
    },
    "Tamil": {
        "wheat": (
            "🌾 **கோதுமை சாகுபடி வழிகாட்டி:**\n"
            "• விதைக்கும் நேரம்: அக்டோபர்–நவம்பர் (ரபி பருவம்)\n"
            "• மண்: நன்கு வடிகட்டும் களிமண், pH 6–7.5\n"
            "• நீர்: 4–6 முறை நீர்ப்பாசனம்; முளைப்பு, கதிர் கட்டும் நேரம் முக்கியம்\n"
            "• உரம்: ஹெக்டேருக்கு 120kg N, 60kg P, 40kg K\n"
            "• நோய்கள்: துரு (Propiconazole தெளிக்கவும்), கரி நோய்\n"
            "• விளைச்சல்: ஹெக்டேருக்கு 35–45 குவிண்டால்\n\n"
            "💡 குறிப்பு: HD-2967 அல்லது PBW-343 விதைகளை பயன்படுத்தவும்."
        ),
        "default": (
            "வணக்கம்! நான் KrishiBot, உங்கள் AI விவசாய ஆலோசகர்! 🌱\n\n"
            "நான் இதில் உதவ முடியும்:\n"
            "• மண் பரிசோதனை மற்றும் உர பரிந்துரை\n"
            "• பயிர் தேர்வு மற்றும் விதைக்கும் காலம்\n"
            "• பூச்சி மற்றும் நோய் கட்டுப்பாடு\n"
            "• நீர்ப்பாசன மேலாண்மை\n"
            "• அரசு திட்டங்கள் மற்றும் மானியங்கள்\n\n"
            "உங்கள் கேள்வியை கேளுங்கள்!"
        ),
    },
    "Kannada": {
        "wheat": (
            "🌾 **ಗೋಧಿ ಕೃಷಿ ಮಾರ್ಗದರ್ಶಿ:**\n"
            "• ಬಿತ್ತನೆ: ಅಕ್ಟೋಬರ್–ನವೆಂಬರ್ (ರಬಿ ಋತು)\n"
            "• ಮಣ್ಣು: ಲೋಮ್, ನೀರು ಚೆನ್ನಾಗಿ ಇಳಿಯುವ, pH 6–7.5\n"
            "• ನೀರು: 4–6 ನೀರಾವರಿ; ಮೊಳಕೆ, ಕಂಬಿ ದಶೆ ಮುಖ್ಯ\n"
            "• ಗೊಬ್ಬರ: ಹೆ.ಗೆ 120kg N, 60kg P, 40kg K\n"
            "• ರೋಗಗಳು: ತುಕ್ಕು (Propiconazole), ಕಪ್ಪು ನಂಜು\n"
            "• ಇಳುವರಿ: 35–45 ಕ್ವಿಂಟಾಲ್/ಹೆಕ್ಟೇರ್\n\n"
            "💡 ಸಲಹೆ: HD-2967 ಅಥವಾ PBW-343 ಬಿತ್ತನೆ ಬೀಜ ಬಳಸಿ."
        ),
        "default": (
            "ನಮಸ್ಕಾರ! ನಾನು KrishiBot, CropOra ನಿಮ್ಮ AI ಕೃಷಿ ಸಲಹೆಗಾರ! 🌱\n\n"
            "ನಾನು ಈ ವಿಷಯಗಳಲ್ಲಿ ಸಹಾಯ ಮಾಡಬಲ್ಲೆ:\n"
            "• ಮಣ್ಣು ಪರೀಕ್ಷೆ ಮತ್ತು ಗೊಬ್ಬರ ಶಿಫಾರಸು\n"
            "• ಬೆಳೆ ಆಯ್ಕೆ ಮತ್ತು ಬಿತ್ತನೆ ಸಮಯ\n"
            "• ಕೀಟ ಮತ್ತು ರೋಗ ನಿಯಂತ್ರಣ\n"
            "• ನೀರಾವರಿ ನಿರ್ವಹಣೆ\n"
            "• ಸರ್ಕಾರಿ ಯೋಜನೆಗಳು ಮತ್ತು ಸಬ್ಸಿಡಿ\n\n"
            "ನಿಮ್ಮ ಪ್ರಶ್ನೆ ಕೇಳಿ!"
        ),
    },
    "Malayalam": {
        "wheat": (
            "🌾 **ഗോതമ്പ് കൃഷി മാർഗ്ഗദർശി:**\n"
            "• വിതക്കൽ: ഒക്‌ടോബർ–നവംബർ (രബി സീസൺ)\n"
            "• മണ്ണ്: ലോം, നല്ല ജലനിര്‍ഗ്ഗമനം, pH 6–7.5\n"
            "• ജലം: 4–6 നനകൾ; വേര് ഉറക്കൽ, കതിർ ഘട്ടം നിർണ്ണായകം\n"
            "• വളം: ഹെക്ടേറിന് 120kg N, 60kg P, 40kg K\n"
            "• രോഗങ്ങൾ: തുരുമ്പ് (Propiconazole), കരി, ഫംഗൽ\n"
            "• വിളവ്: ഹെക്ടേറിന് 35–45 ക്വിൻ്റൽ\n\n"
            "💡 നുറുങ്ങ്: HD-2967 അല്ലെങ്കിൽ PBW-343 വിത്ത് ഉപയോഗിക്കുക."
        ),
        "default": (
            "നമസ്കാരം! ഞാൻ KrishiBot, CropOra-ന്റെ AI കൃഷി ഉപദേശകൻ! 🌱\n\n"
            "ഞാൻ ഇക്കാര്യങ്ങളിൽ സഹായിക്കാം:\n"
            "• മണ്ണ് പരിശോധനയും വളം ശുപാർശയും\n"
            "• വിള തിരഞ്ഞെടുക്കലും വിതക്കൽ സമയവും\n"
            "• കീടങ്ങളും രോഗ നിയന്ത്രണവും\n"
            "• ജലസേചന മാനേജ്‌മെന്റ്\n"
            "• സർക്കാർ പദ്ധതികളും സബ്‌സിഡിയും\n\n"
            "നിങ്ങളുടെ ചോദ്യം ചോദിക്കൂ!"
        ),
    },
    "Punjabi": {
        "wheat": (
            "🌾 **ਕਣਕ ਦੀ ਖੇਤੀ ਗਾਈਡ:**\n"
            "• ਬਿਜਾਈ: ਅਕਤੂਬਰ–ਨਵੰਬਰ (ਰਬੀ ਸੀਜ਼ਨ)\n"
            "• ਮਿੱਟੀ: ਦੋਮਟ, ਚੰਗੀ ਨਿਕਾਸੀ, pH 6–7.5\n"
            "• ਪਾਣੀ: 4–6 ਸਿੰਚਾਈਆਂ; ਜੜ੍ਹ ਜਮਾਵਟ, ਸਿੱਟਾ ਪੜਾਅ ਮਹੱਤਵਪੂਰਨ\n"
            "• ਖਾਦ: ਪ੍ਰਤੀ ਹੈਕਟੇਅਰ 120kg N, 60kg P, 40kg K\n"
            "• ਬਿਮਾਰੀਆਂ: ਕੁੰਗੀ (Propiconazole), ਸਮੱਟ\n"
            "• ਝਾੜ: 35–45 ਕੁਇੰਟਲ/ਹੈਕਟੇਅਰ\n\n"
            "💡 ਸੁਝਾਅ: HD-2967 ਜਾਂ PBW-343 ਪ੍ਰਮਾਣਿਤ ਬੀਜ ਵਰਤੋ।"
        ),
        "default": (
            "ਸਤ ਸ੍ਰੀ ਅਕਾਲ! ਮੈਂ KrishiBot ਹਾਂ, ਤੁਹਾਡਾ AI ਖੇਤੀਬਾੜੀ ਸਲਾਹਕਾਰ! 🌱\n\n"
            "ਮੈਂ ਇਹਨਾਂ ਵਿਸ਼ਿਆਂ ਵਿੱਚ ਮਦਦ ਕਰ ਸਕਦਾ ਹਾਂ:\n"
            "• ਮਿੱਟੀ ਜਾਂਚ ਅਤੇ ਖਾਦ ਸਿਫ਼ਾਰਸ਼\n"
            "• ਫ਼ਸਲ ਚੋਣ ਅਤੇ ਬਿਜਾਈ ਸਮਾਂ\n"
            "• ਕੀੜੇ ਅਤੇ ਬਿਮਾਰੀ ਕੰਟਰੋਲ\n"
            "• ਸਿੰਚਾਈ ਪ੍ਰਬੰਧਨ\n"
            "• ਸਰਕਾਰੀ ਯੋਜਨਾਵਾਂ ਅਤੇ ਸਬਸਿਡੀ\n\n"
            "ਆਪਣਾ ਸਵਾਲ ਪੁੱਛੋ!"
        ),
    },
}


def _get_topic(msg: str) -> str:
    msg = msg.lower()
    if any(w in msg for w in ["wheat", "గోధుమ", "गेहूं", "கோதுமை", "ಗೋಧಿ", "ഗോതമ്പ്", "ਕਣਕ"]):
        return "wheat"
    if any(w in msg for w in ["rice", "paddy", "వరి", "धान", "நெல்", "ಭತ್ತ", "ഞാറ്", "ਝੋਨਾ"]):
        return "rice"
    if any(w in msg for w in ["soil", "npk", "ph", "నేల", "मिट्टी", "மண்", "ಮಣ್ಣು", "മണ്ണ്", "ਮਿੱਟੀ"]):
        return "soil"
    if any(w in msg for w in ["pest", "disease", "insect", "పురుగు", "कीट", "பூச்சி", "ಕೀಟ", "കീടം", "ਕੀੜਾ"]):
        return "pest"
    if any(w in msg for w in ["water", "irrigation", "drip", "నీరు", "पानी", "தண்ணீர்", "ನೀರು", "ജലം", "ਪਾਣੀ"]):
        return "water"
    if any(w in msg for w in ["fertilizer", "urea", "dap", "ఎరువు", "खाद", "உரம்", "ಗೊಬ್ಬರ", "വളം", "ਖਾਦ"]):
        return "fertilizer"
    if any(w in msg for w in ["scheme", "subsidy", "yojana", "government", "కిసాన్", "किसान", "சேமிப்பு"]):
        return "scheme"
    if any(w in msg for w in ["weather", "rain", "monsoon", "వాతావరణ", "मौसम", "வானிலை", "ಹವಾಮಾನ"]):
        return "weather"
    if any(w in msg for w in ["cotton", "పత్తి", "कपास", "பருத்தி"]):
        return "cotton"
    if any(w in msg for w in ["tomato", "టమాట", "टमाटर", "தக்காளி"]):
        return "tomato"
    return "default"


def _english_response(topic: str, msg: str) -> str:
    if topic == "wheat":
        return ("🌾 **Wheat Farming Guide:**\n"
                "• Sowing: October–November (Rabi season)\n"
                "• Soil: Loamy, well-drained, pH 6–7.5\n"
                "• Water: 4–6 irrigations; critical at CRI, tillering, jointing\n"
                "• Fertilizer: 120kg N, 60kg P, 40kg K per hectare\n"
                "• Diseases: Rust (Propiconazole), Smut, Powdery mildew\n"
                "• Yield: 35–45 quintal/hectare\n\n"
                "💡 Tip: Use HD-2967 or PBW-343 certified seeds.")
    if topic == "rice":
        return ("🌾 **Rice/Paddy Farming Guide:**\n"
                "• Sowing: June–July (Kharif season)\n"
                "• Soil: Heavy clay, pH 5.5–6.5; maintain 5cm standing water\n"
                "• Fertilizer: 100kg N, 50kg P, 50kg K per hectare (3 splits)\n"
                "• Pests: Brown Plant Hopper — Imidacloprid. Stem Borer — Carbofuran\n"
                "• Yield: 45–65 quintal/hectare\n\n"
                "💡 Tip: SRI method doubles yield with less water!")
    if topic == "soil":
        return ("🌱 **Soil Health Guide:**\n"
                "• Test soil every 2 years at KVK\n"
                "• Ideal pH: 6.0–7.5 for most crops\n"
                "• Low pH: Apply lime (CaCO3). High pH: Apply gypsum/sulphur\n"
                "• NPK: N=leaves, P=roots, K=fruits\n\n"
                "💡 Tip: Add vermicompost to improve soil structure.")
    if topic == "pest":
        return ("🐛 **Pest & Disease Management:**\n"
                "• Identify pest before spraying chemicals\n"
                "• Use IPM approach:\n"
                "  1. Monitor every 3–4 days\n"
                "  2. Pheromone traps for bollworm/stem borer\n"
                "  3. Neem oil (3ml/L water) organic option\n"
                "  4. Chemical only after ETL is crossed\n\n"
                "💡 Tip: Tell me the crop and pest for specific advice.")
    if topic == "water":
        return ("💧 **Irrigation & Water Management:**\n"
                "• Drip saves 40–60% water vs flood irrigation\n"
                "• Sprinkler: Best for vegetables and uneven fields\n"
                "• PM Krishi Sinchai Yojana: Up to 90% subsidy on drip/sprinkler!\n\n"
                "💡 Tip: Irrigate in early morning or evening to reduce evaporation.")
    if topic == "fertilizer":
        return ("🧪 **Fertilizer Guide:**\n"
                "• Urea (46% N): Split doses; avoid before rain\n"
                "• DAP (18% N, 46% P): At sowing; great for roots\n"
                "• MOP (60% K): At sowing/transplanting; critical for fruiting\n"
                "• Golden rule: Soil test first, then fertilize!\n\n"
                "💡 Tip: Use CropOra Soil Analysis for a personalized schedule.")
    if topic == "scheme":
        return ("🏛️ **Government Schemes for Farmers:**\n"
                "• PM-Kisan: ₹6,000/year in 3 installments\n"
                "• PMFBY: Crop insurance at 1.5–2% premium\n"
                "• Kisan Credit Card: ₹3 lakh loan at 4% interest\n"
                "• Soil Health Card: Free soil testing\n"
                "• PMKSY: Up to 90% subsidy on drip/sprinkler\n\n"
                "💡 Tip: Visit pmkisan.gov.in or your nearest Gram Panchayat.")
    if topic == "weather":
        return ("⛅ **Weather & Farming:**\n"
                "• Check CropOra home screen for live weather\n"
                "• Monsoon: South India June, North India July\n"
                "• Low rainfall crops: Bajra, Jowar, Groundnut\n"
                "• High rainfall crops: Rice, Jute, Sugarcane\n\n"
                "💡 Tip: Check IMD for 5-day forecast.")
    if topic == "cotton":
        return ("🌿 **Cotton Farming Guide:**\n"
                "• Sowing: April–June. Soil: Black cotton (Vertisol), pH 6–8\n"
                "• Fertilizer: 80kg N, 40kg P, 40kg K per hectare\n"
                "• Pest: Bollworm — use Bt cotton or spray Spinosad\n"
                "• Yield: 15–20 quintal/hectare\n\n"
                "💡 Tip: Bt hybrid cotton reduces pesticide cost significantly.")
    if topic == "tomato":
        return ("🍅 **Tomato Farming Guide:**\n"
                "• Sowing: All year in South; May-June & Sept-Oct in North\n"
                "• Soil: Sandy loam, pH 6–7; avoid waterlogging\n"
                "• Fertilizer: 100kg N, 60kg P, 100kg K per hectare\n"
                "• Diseases: Early/Late Blight — Mancozeb or Copper fungicide\n"
                "• Yield: 250–350 quintal/hectare\n\n"
                "💡 Tip: Black polythene mulching saves water & suppresses weeds.")
    return ("Hello! I'm KrishiBot, your AI Agronomist from CropOra! 🌱\n\n"
            "I can help with:\n"
            "• Soil testing & fertilizer advice\n"
            "• Crop selection & sowing schedules\n"
            "• Pest & disease control\n"
            "• Irrigation & water management\n"
            "• Government schemes & subsidies\n\n"
            "Please describe your farming question!")


def get_ai_reply(message: str, language: str = "English", conversation_history: list = None) -> str:
    if GEMINI_API_KEY:
        try:
            genai.configure(api_key=GEMINI_API_KEY)
            model = genai.GenerativeModel(
                model_name="gemini-1.5-flash",
                system_instruction=FARMING_SYSTEM_PROMPT
            )
            lang_note = ""
            if language.lower() not in ("english", "en"):
                lang_note = f"\n\nIMPORTANT: Respond entirely in {language} script."
            full_msg = message + lang_note
            if conversation_history:
                chat = model.start_chat(history=conversation_history)
                response = chat.send_message(full_msg)
            else:
                response = model.generate_content(full_msg)
            return response.text
        except Exception as e:
            print(f"Gemini error: {e}")

    # Fallback with full language support
    topic = _get_topic(message)
    lang = language.strip()

    if lang in TRANSLATIONS and topic in TRANSLATIONS[lang]:
        return TRANSLATIONS[lang][topic]
    elif lang in TRANSLATIONS:
        return TRANSLATIONS[lang]["default"]
    else:
        return _english_response(topic, message)
