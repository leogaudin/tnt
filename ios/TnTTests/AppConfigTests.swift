import Testing
@testable import TnT

struct AppConfigTests {
	@Test func readsTheCountrySettingsFromInfoPlist() {
		let config = AppConfig(info: ["TntApiUrl": "https://api.example/api", "TntColors": ["main": "00205B"]])
		#expect(config.apiUrl == "https://api.example/api")
		#expect(config.colors["main"] == "00205B")
	}
}

struct CountryTextTests {
	@Test func aCountryIsWrittenInEnglishUnlessItSaysOtherwise() {
		let config = AppConfig(info: [:])
		#expect(config.language == "en")
		#expect(config.stringOverrides.isEmpty)
		#expect(AppConfig(info: ["TntLanguage": ""]).language == "en")
	}

	@Test func readsTheLanguageAndTheOverridesFromInfoPlist() {
		let config = AppConfig(info: ["TntLanguage": "fr", "TntStringOverrides": #"{"markAsReceived":"Reçue"}"#])
		#expect(config.language == "fr")
		#expect(config.stringOverrides == ["markAsReceived": "Reçue"])
		#expect(AppConfig(info: ["TntStringOverrides": "not json"]).stringOverrides.isEmpty)
	}

	@Test(arguments: [("fr", "Connexion"), ("pt", "Entrar")])
	func everyLanguageIsBundledAndTranslatesEverythingTheEnglishOneSays(language: String, login: String) {
		let en = Strings.table(language: "en", overrides: [:])
		let table = Strings.table(language: language, overrides: [:])
		#expect(!en.isEmpty)
		#expect(Set(table.keys) == Set(en.keys))
		for (key, text) in en where !text.isEmpty { #expect(table[key] != text || key == "location" || key == "toastLocation", "\(language).\(key) is not translated") }
		#expect(table["login"] == login)
	}

	@Test func anOverrideWinsOverTheLanguageAndOnlyForItsKey() {
		let plain = Strings.table(language: "en", overrides: [:])
		let liberia = Strings.table(language: "en", overrides: ["markAsReceived": "Mark as received (Principal only)"])
		#expect(plain["markAsReceived"] == "Mark as received (HT only)")
		#expect(liberia["markAsReceived"] == "Mark as received (Principal only)")
		#expect(liberia["send"] == plain["send"])
	}

	@Test func aLanguageWithoutAFileFallsBackToEnglish() {
		#expect(Strings.table(language: "xx", overrides: [:]) == Strings.table(language: "en", overrides: [:]))
	}

	@Test func theBoxTitleTakesTheBoxId() {
		let texts = Strings.table(language: AppConfig.current.language, overrides: AppConfig.current.stringOverrides)
		#expect(Strings.boxTitle("abc") == texts["boxTitle"]?.replacingOccurrences(of: "{id}", with: "abc"))
		#expect(Strings.boxTitle("abc").hasSuffix("abc"))
	}
}
