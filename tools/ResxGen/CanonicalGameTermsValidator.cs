namespace MuMain.Tools.ResxGen;

/// Keeps official MU class names invariant across every supported locale.
///
/// Class names are gameplay identifiers, not prose. In particular, item
/// requirements must keep using the names shown by the character-selection
/// screen so a translation can never turn "Dark Knight" into a different
/// label such as "Cavaleiro das Trevas".
internal static class CanonicalGameTermsValidator
{
    private static readonly IReadOnlyDictionary<string, IReadOnlyList<string>> RequiredTermsByKey =
        BuildRequiredTermsByKey();

    public static void Validate(
        string groupName,
        Dictionary<string, Dictionary<string, ResxRawEntry>> perLocale)
    {
        if (!string.Equals(groupName, "Game", StringComparison.Ordinal))
        {
            return;
        }

        foreach (var (key, requiredTerms) in RequiredTermsByKey)
        {
            foreach (var (locale, entries) in perLocale)
            {
                if (!entries.TryGetValue(key, out var entry))
                {
                    continue;
                }

                foreach (var requiredTerm in requiredTerms)
                {
                    if (!entry.Value.Contains(requiredTerm, StringComparison.Ordinal))
                    {
                        throw new ResxLoadException(
                            $"Game.{locale}.resx entry '{key}' must preserve the official " +
                            $"MU class name '{requiredTerm}' exactly.");
                    }
                }
            }
        }
    }

    private static IReadOnlyDictionary<string, IReadOnlyList<string>> BuildRequiredTermsByKey()
    {
        var result = new Dictionary<string, IReadOnlyList<string>>(StringComparer.Ordinal);

        foreach (var className in new[]
                 {
                     "Dark Wizard", "Dark Knight", "Elf", "Magic Gladiator", "Dark Lord",
                     "Soul Master", "Blade Knight", "Muse Elf", "Blade Master", "Grand Master",
                     "High Elf", "Lord Emperor", "Summoner", "Bloody Summoner",
                     "Dimension Master", "Rage Fighter", "Fist Master",
                 })
        {
            result[className] = new[] { className };
        }

        // Item names, requirements and skill restrictions used by the legacy
        // inventory tooltip renderer. The surrounding sentence stays localized;
        // only the official class identifier is invariant.
        result["Heart of Dark Lord"] = new[] { "Dark Lord" };
        result["Knight specific skill"] = new[] { "Dark Knight" };
        result["Dark Lord exclusive skill"] = new[] { "Dark Lord" };
        result["Magic Gladiator, Dark lord"] = new[] { "Magic Gladiator", "Dark Lord" };
        result["Only the Elf can be a guardian to give power to the Wolf statue!"] = new[] { "Elf" };
        result["Increases your luck to create Wings of Elf."] = new[] { "Elf" };
        result["Talisman of Wings of Elf"] = new[] { "Elf" };
        result["Dark Lord use only."] = new[] { "Dark Lord" };
        result["If you are a Dark Wizard, exclusive item"] = new[] { "Dark Wizard" };
        result["for Dark Wizard will be created."] = new[] { "Dark Wizard" };

        // Character descriptions are guarded too so the same class never has
        // two visible names in different screens.
        result["LorenIsTheNameOfA"] = new[] { "Dark Knight" };
        result["ComplexCharacterThatHasACharacteristics"] = new[] { "Dark Knight", "Dark Wizard" };

        return result;
    }
}
