-- BCS_Talents.lua : talents de toutes les classes (OctoWoW / Turtle WoW), client anglais ET francais.
-- Textes releves dans les fichiers du jeu (Talent.dbc + Spell.dbc). helper.lua lit deja la plupart des textes anglais (Localization.lua) ; ici :
--   1. les textes anglais qui lui manquaient ou qui ont change sur le serveur ;
--   2. tous les textes francais.
-- Les motifs sont compares au texte PLIE (BCS.FoldText : minuscules, sans accents). "5%" ou "5 %" selon les phrases.
-- Lua 5.0 : pas de '#', pas de string.match.
BCS = BCS or {}

local gsub, strlower, strfind = string.gsub, string.lower, string.find
local getn = table.getn

-- lettres accentuees UTF-8 "\195\xxx" -> lettre simple
local PLAIN = {}
local function plain(letter, first, last)
	for b = first, last do
		PLAIN[string.char(195, b)] = letter
		PLAIN[string.char(195, b + 32)] = letter
	end
end
plain("a", 128, 133)
plain("c", 135, 135)
plain("e", 136, 139)
plain("i", 140, 143)
plain("o", 146, 150)
plain("u", 153, 156)

function BCS.FoldText(s)
	s = gsub(s, "\195[\128-\191]", function(c) return PLAIN[c] or c end)
	s = gsub(s, "\226\128\153", "'")        -- apostrophe typographique
	s = gsub(s, "\226\128\175", " ")        -- espaces insecables
	s = gsub(s, "\194\160", " ")
	return strlower(s)
end

-- { motif, cle pour la 1re valeur, cle pour la 2e valeur (facultatif) }. Une table de cles = la valeur compte pour chacune.
-- Cles : voir le tableau APPLY de helper.lua.
BCS.TALENT_RULES = {
	-- ===== anglais : textes absents ou perimes dans helper.lua =====
	-- Voleur : Precision. "melee weapons" = mele seulement ; la version recente du client dit "melee and ranged attacks"
	{ "increases your chance to hit with melee weapons by (%d+)%%", "melee_only_hit" },
	{ "increases your chance to hit with melee and ranged attacks by (%d+)%%", "hit" },
	{ "your chance to hit with your offhand weapon by (%d+)%%", "offhand_hit" },                         -- Guerrier : Dual Wield Specialization
	{ "chance to hit with wands.- by %d+%% and (%d+)%%", "ranged_hit" },                                 -- Mage / Pretre : Wand Specialization
	{ "^increases your critical strike chance by (%d+)%%", "ranged_crit" },                              -- Voleur : Malice
	{ "increases your parry chance and attack speed by (%d+)%%", "haste" },                              -- Chasseur : Swift Reflexes
	{ "increases your total intellect by %d+%% and your spell casting speed by (%d+)%%", "spell_haste" },-- Pretre : Mental Strength
	{ "causes your attacks to ignore (%d+) of your target's armor%.", "armor_pen" },                     -- Voleur : Serrated Blades
	{ "reduces your target's resistance to all your spells by (%d+)", "spell_pen" },                     -- Mage : Arcane Subtlety
	{ "critical strike chance of your arcane spells by an additional (%d+)%%", "mage_arcane_spells" },   -- Mage : Arcane Impact
	{ "critical strike chance of your instant cast spells by (%d+)%%", "shaman_instant_spells" },        -- Chaman : Element's Grace

	-- ===== francais =====
	-- toucher
	{ "augmente vos chances de toucher avec les armes de melee de (%d+) ?%%", { "hit", "melee_only_hit" } },
	{ "augmente vos chances de toucher de (%d+) ?%%, et de (%d+) ?%% supplementaires lorsque vous maniez deux armes", "hit", "surefooted" },
	{ "augmente egalement de (%d+) ?%% vos chances de toucher avec les attaques en melee et les sorts", { "hit", "spell_hit" } },
	{ "augmente vos chances de toucher avec les sorts et attaques de melee de (%d+) ?%%", { "hit", "spell_hit" } },
	{ "augmente de (%d+) ?%% vos chances de toucher avec les sorts et les attaques en melee", { "hit", "spell_hit" } },
	{ "et de (%d+) ?%% vos chances de toucher avec cette arme", "offhand_hit" },
	{ "et de (%d+) ?%% vos degats et vos chances de toucher avec les baguettes", "ranged_hit" },
	{ "reduit de (%d+) ?%% les chances que votre adversaire resiste a vos sorts de givre ou de feu", { "spell_hit_fire", "spell_hit_frost" } },
	{ "reduit de (%d+) ?%% les chances que votre adversaire resiste a vos sorts des arcanes", "spell_hit_arcane" },
	{ "reduit de (%d+) ?%% les chances qu'ont les ennemis de resister a vos sorts du sacre et de discipline", "spell_hit_holy" },
	{ "reduit de (%d+) ?%% les chances de votre cible de resister a vos sorts d'ombre", "spell_hit_shadow" },
	{ "reduit de (%d+) ?%% les chances de vos ennemis de resister a vos sorts d'affliction", "spell_hit_shadow" },
	-- critique a distance
	{ "augmente vos chances de coup critique avec les armes a distance de (%d+) ?%%", "ranged_crit" },
	{ "augmente de (%d+) ?%% vos chances d'infliger un coup critique avec toutes vos attaques", "ranged_crit" },
	{ "^augmente vos chances d'infliger un coup critique de (%d+) ?%%", "ranged_crit" },
	-- regeneration, hate
	{ "vous confere (%d+) ?%% de votre vitesse de recuperation du mana", "casting" },
	{ "vous permet de conserver (%d+) ?%% de votre vitesse de recuperation du mana", "casting" },
	{ "votre intelligence totale et de (%d+) ?%% votre vitesse d'incantation", "spell_haste" },
	{ "zele augmente votre vitesse d'attaque et d'incantation de (%d+) ?%% supplementaires par cumul", "vengeful_strikes" },
	{ "augmente votre vitesse d'attaque en melee de (%d+) ?%%", "haste" },
	{ "augmente de (%d+) ?%% vos chances de parade et votre vitesse d'attaque", "haste" },
	-- penetration
	{ "vos attaques ignorent (%d+) points d'armure de la cible par niveau", "master_of_arms" },
	{ "permet a vos attaques d'ignorer (%d+) points d'armure de votre cible", "armor_pen" },
	{ "reduit de (%d+) la resistance de votre cible a tous les types de magie", "spell_pen" },
	-- soins, armure, blocage
	{ "par les sorts d'un montant au maximum egal a (%d+) ?%% de votre total d'esprit", "spiritual_guidance" },
	{ "augmente les effets de votre sort feu interieur de (%d+) ?%%", "improved_inner_fire" },
	{ "d'un montant pouvant atteindre (%d+) ?%% de l'armure conferee par vos objets", "ironclad" },
	{ "augmente le score d'armure des objets de (%d+) ?%%", "toughness" },
	{ "augmente en outre la valeur de blocage de (%d+) ?%%", "enhancing_totems" },
	{ "augmente de (%d+) ?%% les degats absorbes par votre bouclier", "block_mod" },
	{ "et de (%d+) ?%% la quantite de degats absorbes par votre bouclier", "block_mod" },
	{ "augmente de (%d+) ?%% le nombre de points de degats bloques", "block_mod" },
	-- critique de certains sorts
	{ "critique avec votre sort eclat lunaire de (%d+) ?%%", "druid_moonfire" },
	{ "critique avec votre sort retablissement de (%d+) ?%%", "druid_regrowth" },
	{ "critique avec vos sorts lumiere sacree et eclair lumineux de (%d+) ?%%", { "paladin_holy_light", "paladin_flash" } },
	{ "critique avec horion sacre de (%d+) ?%%", "paladin_shock" },
	{ "augmente de (%d+) ?%% vos chances d'infliger un coup critique avec vos sorts de destruction", { "warlock_destruction_spells", "warlock_searing_pain" } },
	{ "augmente de (%d+) ?%% les chances d'infliger un coup critique avec votre sort douleur brulante", "warlock_searing_pain" },
	{ "augmente de (%d+) ?%% supplementaires vos chances d'infliger un coup critique avec vos sorts des arcanes", "mage_arcane_spells" },
	{ "augmente de (%d+) ?%% les chances d'infliger un coup critique avec vos sorts trait de feu et brulure", { "mage_fireblast", "mage_scorch" } },
	{ "augmente de (%d+) ?%% vos chances de realiser un coup critique avec votre sort choc de flammes", "mage_flamestrike" },
	{ "augmente de (%d+) ?%% vos chances d'infliger un coup critique avec vos sorts de feu",
		{ "mage_fire_spells", "mage_fireblast", "mage_flamestrike", "mage_scorch" } },
	{ "augmente de (%d+) ?%% vos chances d'infliger un coup critique avec tous vos sorts contre les cibles gelees", "mage_shatter" },
	{ "critique avec vos sorts du sacre et de discipline de (%d+) ?%%", { "priest_holy_spells", "priest_discipline_spells" } },
	{ "augmente de (%d+) ?%% les degats de vos sorts et vos chances d'obtenir un coup critique avec vos sorts offensifs", "priest_offensive_spells" },
	{ "critique avec vos sorts eclair et chaine d'eclairs de (%d+) ?%%", { "shaman_lightning_bolt", "shaman_chain_lightning" } },
	{ "critique avec vos sorts de soins et d'eclair de (%d+) ?%%",
		{ "shaman_lightning_bolt", "shaman_chain_lightning", "shaman_lightning_shield", "shaman_healing_spells" } },
	{ "augmente de (%d+) ?%% les chances de coup critique de vos sorts instantanes", "shaman_instant_spells" },
}

local function give(add, key, value)
	if not key or not value then return end
	value = tonumber(value)
	if type(key) == "table" then
		for i = 1, getn(key) do add(key[i], value) end
	else
		add(key, value)
	end
end

-- Lit une ligne d'infobulle de talent ; add(cle, valeur) est appele pour chaque bonus trouve
function BCS.ReadTalentText(text, add)
	local low = BCS.FoldText(text)
	local rules = BCS.TALENT_RULES
	for i = 1, getn(rules) do
		local r = rules[i]
		local _, _, v1, v2 = strfind(low, r[1])
		if v1 then
			give(add, r[2], v1)
			give(add, r[3], v2)
		end
	end
end
