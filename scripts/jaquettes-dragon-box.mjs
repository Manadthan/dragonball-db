// Import des jaquettes décrites par un manifeste (slug → sources) vers le bucket public `dragonball-visuels` (WebP 300w + 680w) :
//   - data/dragon-box-couvertures.json : 12 coffrets DVD Dragon Box
//       · 5 coffrets japonais (DB, DBZ Vol. 1 & 2, DBGT, The Movies) via les scans Kanzenshuu (face avant recadrée)
//       · 7 coffrets américains FUNimation (Dragon Box Z Vol. 1 à 7) via Blu-ray.com + fallback Kanzenshuu
//   - data/video-japon-couvertures.json : DVD et Blu-ray japonais du guide Kanzenshuu
//       (Dragon Ball Kai, Dragon Ball Super, The Movies Blu-ray, Battle of Gods, Jump Super Anime Tour)
//
// Usages :
//   node scripts/jaquettes-dragon-box.mjs --verifier            (vérifie le téléchargement et les dimensions de tous les visuels)
//   node scripts/jaquettes-dragon-box.mjs --ecrire              (importe les jaquettes manquantes)
//   node scripts/jaquettes-dragon-box.mjs --ecrire --forcer     (remplace aussi les jaquettes déjà présentes)
//
// Variables requises pour --ecrire :
//   SUPABASE_URL (ou SUPABASE_PROJECT_REF) + SUPABASE_SECRET_KEY (ou SUPABASE_ACCESS_TOKEN via API Management)

import { readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { createClient } from "@supabase/supabase-js";
import sharp from "sharp";

const BUCKET = "dragonball-visuels";
const TAILLES = [300, 680];
const CONCURRENCE = 4;
const __dir = dirname(fileURLToPath(import.meta.url));
const MANIFESTES = ["dragon-box-couvertures.json", "video-japon-couvertures.json"];
const manifeste = Object.assign(
  {},
  ...MANIFESTES.map((fichier) =>
    JSON.parse(readFileSync(join(__dir, "data", fichier), "utf8")),
  ),
);

const pause = (ms) => new Promise((r) => setTimeout(r, ms));

async function resoudreConfigSupabase() {
  const ref = process.env.SUPABASE_PROJECT_REF?.trim();
  const url = (
    process.env.SUPABASE_URL?.trim() ||
    process.env.NEXT_PUBLIC_SUPABASE_URL?.trim() ||
    (ref ? `https://${ref}.supabase.co` : "")
  ).replace(/\/+$/, "");

  let secretKey = process.env.SUPABASE_SECRET_KEY?.trim() || "";
  if (!secretKey && ref && process.env.SUPABASE_ACCESS_TOKEN?.trim()) {
    const res = await fetch(
      `https://api.supabase.com/v1/projects/${ref}/api-keys?reveal=true`,
      {
        headers: {
          Authorization: `Bearer ${process.env.SUPABASE_ACCESS_TOKEN.trim()}`,
        },
      },
    );
    if (!res.ok) {
      throw new Error(`API Management Supabase (api-keys) HTTP ${res.status}`);
    }
    const cles = await res.json();
    const cle =
      cles.find((k) => k.type === "secret" && k.api_key) ??
      cles.find((k) => k.name === "service_role" && k.api_key);
    secretKey = cle?.api_key ?? "";
    if (secretKey && process.env.GITHUB_ACTIONS === "true") {
      console.log(`::add-mask::${secretKey}`);
    }
  }

  if (!url || !secretKey) {
    throw new Error(
      "Variables Supabase requises : SUPABASE_URL (ou SUPABASE_PROJECT_REF) et SUPABASE_SECRET_KEY (ou SUPABASE_ACCESS_TOKEN).",
    );
  }
  return { url, secretKey };
}

async function telechargerJaquette(slug) {
  const entree = manifeste[slug];
  const sources = entree?.sources ?? [];
  let erreur = "aucune source";

  for (const source of sources) {
    for (let essai = 1; essai <= 3; essai++) {
      const res = await fetch(source.url, {
        headers: {
          "User-Agent": "Mozilla/5.0 (compatible; dragonball-db/1.0)",
        },
        signal: AbortSignal.timeout(15_000),
      }).catch((e) => ({ ok: false, status: e.message }));

      if (!res.ok) {
        erreur = `HTTP ${res.status} (${source.url})`;
        if (essai < 3 && res.status !== 404) {
          await pause(1000 * essai);
          continue;
        }
        break;
      }

      const brut = Buffer.from(await res.arrayBuffer());
      if (brut.length < 1500) {
        erreur = `image vide (${brut.length} o)`;
        break;
      }

      const meta = await sharp(brut)
        .metadata()
        .catch(() => null);
      if (
        !meta?.width ||
        !meta?.height ||
        meta.width < 100 ||
        meta.height < 140
      ) {
        erreur = `dimensions invalides (${meta?.width}x${meta?.height})`;
        break;
      }

      let octets = brut;
      let width = meta.width;
      let height = meta.height;

      if (source.crop) {
        const { left, top, width: cw, height: ch } = source.crop;
        if (meta.width < left + cw || meta.height < top + ch) {
          erreur = `zone de recadrage hors limites (${meta.width}x${meta.height})`;
          break;
        }
        octets = await sharp(brut)
          .extract({ left, top, width: cw, height: ch })
          .png()
          .toBuffer();
        width = cw;
        height = ch;
      }

      return { octets, width, height, url: source.url };
    }
  }

  throw new Error(`${slug} : ${erreur}`);
}

async function televerserAvecReessai(supabase, chemin, webp) {
  let dernierErreur = null;
  for (let essai = 1; essai <= 4; essai++) {
    const { error } = await supabase.storage.from(BUCKET).upload(chemin, webp, {
      contentType: "image/webp",
      cacheControl: "31536000",
      upsert: true,
    });
    if (!error) return;
    dernierErreur = error;
    if (essai < 4) await pause(1000 * essai);
  }
  throw new Error(`upload ${chemin} : ${dernierErreur.message}`);
}

async function convertirEtPublier(supabase, slug, octets, version) {
  const cle = `${slug}-${version}`;
  for (const largeur of TAILLES) {
    const webp = await sharp(octets)
      .resize({ width: largeur, withoutEnlargement: true })
      .webp({ quality: 88, effort: 5 })
      .toBuffer();
    await televerserAvecReessai(supabase, `${cle}-${largeur}.webp`, webp);
  }
  const { error: errDb } = await supabase
    .schema("dragonball")
    .from("objets")
    .update({ image_path: cle, updated_at: new Date().toISOString() })
    .eq("slug", slug);
  if (errDb) throw new Error(`maj objets.${slug} : ${errDb.message}`);
  return cle;
}

async function verifierSources() {
  const slugs = Object.keys(manifeste);
  let ok = 0;
  let erreurs = 0;
  for (const slug of slugs) {
    try {
      const { width, height, url } = await telechargerJaquette(slug);
      ok++;
      console.log(`  ✓ ${slug} (${width}×${height}) ← ${url}`);
    } catch (e) {
      erreurs++;
      console.error(`  ✗ ${e.message}`);
    }
  }
  console.log(
    `\nVérification des jaquettes vidéo : ${ok}/${slugs.length} OK, ${erreurs} erreur(s).`,
  );
  if (erreurs > 0) process.exit(1);
}

async function main() {
  const args = new Set(process.argv.slice(2));
  const verifier = args.has("--verifier");
  const ecrire = args.has("--ecrire");
  const forcer = args.has("--forcer");

  if (verifier) {
    await verifierSources();
    return;
  }

  if (!ecrire) {
    console.log(
      "Mode aperçu uniquement. Ajoutez `--verifier` pour tester les sources ou `--ecrire` pour publier les jaquettes vidéo dans Supabase.",
    );
    return;
  }

  const { url, secretKey } = await resoudreConfigSupabase();
  const supabase = createClient(url, secretKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });

  const { data: objets, error } = await supabase
    .schema("dragonball")
    .from("objets")
    .select("slug, image_path")
    .eq("categorie", "video")
    .in("slug", Object.keys(manifeste))
    .order("slug");
  if (error) throw new Error(`lecture objets : ${error.message}`);

  const aTraiter = (objets ?? []).filter(
    (o) => manifeste[o.slug] && (forcer || !o.image_path),
  );
  console.log(
    `Vidéo (Dragon Box et Kanzenshuu) : ${objets?.length ?? 0} objet(s) en base, ${aTraiter.length} jaquette(s) à importer.`,
  );

  const version = `v${Date.now().toString(36).slice(-5)}`;
  let ok = 0;
  let erreurs = 0;
  const file = [...aTraiter];

  async function travailleur() {
    while (file.length > 0) {
      const item = file.shift();
      if (!item) break;
      try {
        const { octets, width, height } = await telechargerJaquette(item.slug);
        const cle = await convertirEtPublier(
          supabase,
          item.slug,
          octets,
          version,
        );
        ok++;
        console.log(`  ✓ ${item.slug} (${width}×${height}) → ${cle}`);
      } catch (e) {
        erreurs++;
        console.error(`  ✗ ${e.message}`);
      }
    }
  }

  await Promise.all(Array.from({ length: CONCURRENCE }, () => travailleur()));

  console.log(
    `\nBilan des jaquettes vidéo : ${ok}/${aTraiter.length} publiée(s), ${erreurs} erreur(s).`,
  );
  if (erreurs > 0) process.exit(1);
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
