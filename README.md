# Solenzara 2026 🌊

Site des vacances en Corse (17 → 24 octobre 2026) — https://charlp0.github.io/solenzara2026/

- **💡 Idées** : blocs votables (❤️) par catégorie, filtres beau temps / plan pluie
- **📅 Planning** : glisser-déposer (ou taper) les blocs dans la semaine, compteur voiture par jour, coucher de soleil, météo live à J-16
- **🗺️ Carte** : villa + toutes les idées (Leaflet/OSM)
- **💬 Chat** : dock permanent sous les onglets — questions à Claude (lues chaque matin), qui peut aussi pousser des idées via `corse_blocks_extra`
- **Synchro** : Supabase (tables `corse_*`, à créer avec `supabase_corse.sql`) ; fallback localStorage sinon

Côté Claude : `Claude/scripts/check_corse_chat.sh` liste les questions sans réponse.
