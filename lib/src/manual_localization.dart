Map<String, String> getLocalizedText(String languageCode) {
  switch (languageCode) {
    case 'ar':
      return {
        "title": "تحديث متاح!",
        "message": "قم بتحديث التطبيق الآن للحصول على الميزات الجديدة.",
        "updateNow": "تحديث الآن",
        "runningAnIssue": "تواجه مشكلة؟",
        "contactUs": "تواصل معنا",
        "optionalBadge": "تحديث اختياري",
        "forcedBadge": "تحديث مطلوب",
        "optionalTitle": "إصدار جديد متاح",
        "optionalMessage":
            "يمكنك التحديث الآن أو لاحقاً، وسيستمر التطبيق في العمل بشكل طبيعي.",
        "forcedMessage":
            "هذا الإصدار لم يعد مدعوماً. حدّث التطبيق للمتابعة.",
        "whatsNew": "ما الجديد",
        "later": "لاحقاً",
      };
    case 'es':
      return {
        "title": "¡Actualización disponible!",
        "message": "Actualice la aplicación ahora para obtener nuevas funciones.",
        "updateNow": "Actualizar ahora",
        "runningAnIssue": "Estoy enfrentando un problema?",
        "contactUs": "Contáctenos",
        "optionalBadge": "Actualización opcional",
        "forcedBadge": "Actualización necesaria",
        "optionalTitle": "Nueva versión disponible",
        "optionalMessage":
            "Puede actualizar ahora o más tarde; la aplicación seguirá funcionando con normalidad.",
        "forcedMessage":
            "Esta versión ya no es compatible. Actualice la aplicación para continuar.",
        "whatsNew": "Novedades",
        "later": "Más tarde",
      };
    case 'fr':
      return {
        "title": "Mise à jour disponible!",
        "message": "Mettez à jour l'application maintenant pour obtenir de nouvelles fonctionnalités.",
        "updateNow": "Mettre à jour maintenant",
        "runningAnIssue": "Je rencontre un problème?",
        "contactUs": "Contactez nous",
        "optionalBadge": "Mise à jour facultative",
        "forcedBadge": "Mise à jour requise",
        "optionalTitle": "Nouvelle version disponible",
        "optionalMessage":
            "Vous pouvez mettre à jour maintenant ou plus tard ; l'application continue de fonctionner normalement.",
        "forcedMessage":
            "Cette version n'est plus prise en charge. Mettez à jour l'application pour continuer.",
        "whatsNew": "Nouveautés",
        "later": "Plus tard",
      };
    case 'de':
      return {
        "title": "Update verfügbar!",
        "message": "Aktualisieren Sie die App jetzt, um neue Funktionen zu erhalten.",
        "updateNow": "Jetzt aktualisieren",
        "runningAnIssue": "Ich habe ein Problem?",
        "contactUs": "Kontaktiere uns",
        "optionalBadge": "Optionales Update",
        "forcedBadge": "Update erforderlich",
        "optionalTitle": "Neue Version verfügbar",
        "optionalMessage":
            "Sie können jetzt oder später aktualisieren; die App funktioniert weiterhin normal.",
        "forcedMessage":
            "Diese Version wird nicht mehr unterstützt. Bitte aktualisieren Sie die App, um fortzufahren.",
        "whatsNew": "Neuigkeiten",
        "later": "Später",
      };
    default:
      return {
        "title": "Update Available!",
        "message": "Update the app now to get new features.",
        "updateNow": "Update Now",
        "runningAnIssue": "Running into an issue?",
        "contactUs": "Contact Us",
        "optionalBadge": "Optional update",
        "forcedBadge": "Required update",
        "optionalTitle": "New version available",
        "optionalMessage":
            "You can update now or later. The app keeps working as usual.",
        "forcedMessage":
            "This version is no longer supported. Update the app to continue.",
        "whatsNew": "What's new",
        "later": "Later",
      };
  }
}
