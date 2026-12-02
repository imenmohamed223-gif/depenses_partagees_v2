
"""Test de bout en bout sur le VRAI projet Firebase, avec de vrais comptes.

Reproduit ce que fait l'application (mêmes documents, mêmes champs) avec
3 comptes : création de groupe, adhésion par code, dépenses, remboursement,
archivage, départ, et vérifie que les règles Firestore refusent ce qui est
interdit. Les données restent en place pour être vues dans l'application.

Utilisation :
    python -I outils/test_comptes_reels.py <mot_de_passe> [jeton_debug_app_check]

Les comptes (amine/sarra/youssef.test@example.com) sont créés au premier
lancement puis réutilisés.
"""
import json
import random
import string
import sys
import urllib.error
import urllib.request
from datetime import datetime, timedelta, timezone
from pathlib import Path

RACINE = Path(__file__).resolve().parent.parent
PROJET = "depenses-partagees-6cff5"
APP_ID = "1:891228920546:web:2a3915233112c245bd9cbb"
FS = (f"https://firestore.googleapis.com/v1/projects/{PROJET}"
      "/databases/(default)/documents")
ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"  # comme code_invitation.dart

COMPTES = [("Amine", "amine.test@example.com"),
           ("Sarra", "sarra.test@example.com"),
           ("Youssef", "youssef.test@example.com")]

resultats = []


def cle_api():
    texte = (RACINE / "lib/firebase_options.dart").read_text(encoding="utf-8")
    bloc = texte.split("FirebaseOptions web")[1]
    return bloc.split("apiKey: '")[1].split("'")[0]


def requete(methode, url, corps=None, entetes=None):
    donnees = None if corps is None else json.dumps(corps).encode()
    req = urllib.request.Request(url, data=donnees, method=methode, headers={
        "Content-Type": "application/json", **(entetes or {})})
    try:
        with urllib.request.urlopen(req, timeout=30) as r:
            return r.status, json.loads(r.read() or b"{}")
    except urllib.error.HTTPError as e:
        return e.code, json.loads(e.read() or b"{}")


# ---- encodage Firestore REST -------------------------------------------
def val(v):
    if isinstance(v, bool):
        return {"booleanValue": v}
    if isinstance(v, int):
        return {"integerValue": str(v)}
    if isinstance(v, float):
        return {"doubleValue": v}
    if isinstance(v, str):
        return {"stringValue": v}
    if isinstance(v, list):
        return {"arrayValue": {"values": [val(x) for x in v]}}
    if isinstance(v, dict):
        return {"mapValue": {"fields": {k: val(x) for k, x in v.items()}}}
    raise TypeError(v)


def champs(d):
    return {k: val(v) for k, v in d.items()}


def iso(dt):  # comme dateVersIso : UTC, millisecondes, suffixe Z
    return dt.astimezone(timezone.utc).strftime("%Y-%m-%dT%H:%M:%S.%f")[:-3] + "Z"


def nouvel_id(n=20):
    return "".join(random.choices(string.ascii_letters + string.digits, k=n))


class Utilisateur:
    def __init__(self, nom, email, uid, jeton, app_check):
        self.nom, self.email, self.uid = nom, email, uid
        self.entetes = {"Authorization": f"Bearer {jeton}"}
        if app_check:
            self.entetes["X-Firebase-AppCheck"] = app_check

    def fs(self, methode, chemin, corps=None):
        return requete(methode, f"{FS}/{chemin}", corps, self.entetes)

    def creer(self, chemin, doc_id, donnees):
        return self.fs("POST", f"{chemin}?documentId={doc_id}",
                       {"fields": champs(donnees)})

    def modifier(self, chemin, donnees):
        masque = "&".join(f"updateMask.fieldPaths={k}" for k in donnees)
        return self.fs("PATCH", f"{chemin}?{masque}&currentDocument.exists=true",
                       {"fields": champs(donnees)})

    def tableau(self, chemin, champ, uid, ajouter):
        op = "appendMissingElements" if ajouter else "removeAllFromArray"
        return requete("POST", f"{FS}:commit".replace("/documents:", "/documents:"),
                       {"writes": [{"transform": {
                           "document": f"projects/{PROJET}/databases/(default)/documents/{chemin}",
                           "fieldTransforms": [{"fieldPath": champ,
                                                op: {"values": [val(uid)]}}]}}]},
                       self.entetes)


def verifier(nom, code, attendu_ok, detail=None):
    ok = (200 <= code < 300) if attendu_ok else code in (403, 400)
    resultats.append(ok)
    attendu = "autorisé" if attendu_ok else "refusé"
    msg = "" if ok else f"  -> HTTP {code} {json.dumps(detail, ensure_ascii=False)[:200]}"
    print(f"  {'OK ' if ok else 'ERR'}  {nom} (attendu : {attendu}){msg}")
    return ok


def connexion(cle, nom, email, mdp, app_check):
    base = "https://identitytoolkit.googleapis.com/v1/accounts"
    code, rep = requete("POST", f"{base}:signUp?key={cle}",
                        {"email": email, "password": mdp, "returnSecureToken": True})
    cree = code == 200
    if not cree:
        if rep.get("error", {}).get("message") != "EMAIL_EXISTS":
            sys.exit(f"Inscription impossible pour {email} : {rep}")
        code, rep = requete("POST", f"{base}:signInWithPassword?key={cle}",
                            {"email": email, "password": mdp,
                             "returnSecureToken": True})
        if code != 200:
            sys.exit(f"Connexion impossible pour {email} : {rep}")
    requete("POST", f"{base}:update?key={cle}",
            {"idToken": rep["idToken"], "displayName": nom})
    u = Utilisateur(nom, email, rep["localId"], rep["idToken"], app_check)
    # Profil comme AuthService.inscrire (creeLe en heure serveur).
    code, det = requete("POST", f"{FS}:commit", {"writes": [{
        "update": {"name": f"projects/{PROJET}/databases/(default)/documents/users/{u.uid}",
                   "fields": champs({"nom": nom, "email": email})},
        "updateTransforms": [{"fieldPath": "creeLe",
                              "setToServerValue": "REQUEST_TIME"}]}]}, u.entetes)
    verifier(f"{'inscription' if cree else 'connexion'} + profil de {nom}", code, True, det)
    return u


def depense(auteur, groupe, libelle, montant, payeur, parts, categorie, jours):
    did = nouvel_id()
    donnees = {"id": did, "groupeId": groupe, "libelle": libelle,
               "montant": montant, "payeur": payeur.uid,
               "parts": {u.uid: p for u, p in parts.items()},
               "categorie": categorie,
               "date": iso(datetime.now(timezone.utc) - timedelta(days=jours)),
               "auteur": auteur.uid}
    assert sum(parts.values()) == montant
    return did, auteur.creer(f"groupes/{groupe}/depenses", did, donnees)


def creer_groupe(createur, nom):
    code = "".join(random.choices(ALPHABET, k=6))
    donnees = {"id": code, "nom": nom, "devise": "TND",
               "createur": createur.uid, "membres": [createur.uid],
               "creeLe": iso(datetime.now(timezone.utc)), "archive": False}
    c, det = createur.creer("groupes", code, donnees)
    verifier(f"{createur.nom} crée le groupe « {nom} » (code {code})", c, True, det)
    return code


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    mdp = sys.argv[1]
    cle = cle_api()
    app_check = None
    if len(sys.argv) > 2:
        c, rep = requete("POST", f"https://firebaseappcheck.googleapis.com/v1/projects/"
                         f"{PROJET}/apps/{APP_ID}:exchangeDebugToken?key={cle}",
                         {"debugToken": sys.argv[2]})
        app_check = rep.get("token") if c == 200 else None
        print("App Check :", "OK" if app_check else f"refusé ({c})")

    print("\n1. Comptes")
    a, s, y = (connexion(cle, n, e, mdp, app_check) for n, e in COMPTES)

    print("\n2. Groupe principal et invitations")
    g = creer_groupe(a, "Colocation (test)")
    c, det = y.fs("GET", f"groupes/{g}/depenses")
    verifier("Youssef (pas encore membre) lit les dépenses", c, False, det)
    c, det = s.modifier(f"groupes/{g}", {"membres": [s.uid]})
    verifier("Sarra remplace la liste des membres par elle seule", c, False, det)
    for u in (s, y):
        c, det = u.tableau(f"groupes/{g}", "membres", u.uid, True)
        verifier(f"{u.nom} rejoint avec le code {g}", c, True, det)
    c, det = s.modifier(f"groupes/{g}", {"nom": "Piraté"})
    verifier("Sarra (non créatrice) renomme le groupe", c, False, det)
    c, det = a.modifier(f"groupes/{g}", {"nom": "Colocation Tunis (test)"})
    verifier("Amine (créateur) renomme le groupe", c, True, det)

    print("\n3. Dépenses")
    d1, (c, det) = depense(a, g, "Courses Carrefour", 30000, a,
                           {a: 10000, s: 10000, y: 10000}, "courses", 3)
    verifier("Amine ajoute 30,000 DT partagés en 3", c, True, det)
    _, (c, det) = depense(s, g, "Facture STEG", 45000, s,
                          {a: 15000, s: 15000, y: 15000}, "factures", 2)
    verifier("Sarra ajoute 45,000 DT partagés en 3", c, True, det)
    _, (c, det) = depense(y, g, "Restaurant", 12000, y,
                          {a: 4000, s: 4000, y: 4000}, "restauration", 1)
    verifier("Youssef ajoute 12,000 DT partagés en 3", c, True, det)
    _, (c, det) = depense(s, g, "Fausse dépense", 5000, a, {a: 5000}, "autre", 0)
    # auteur = Sarra mais on falsifie : on réécrit l'auteur pour Amine
    did = nouvel_id()
    c, det = s.creer(f"groupes/{g}/depenses", did, {
        "id": did, "groupeId": g, "libelle": "Usurpation", "montant": 5000,
        "payeur": a.uid, "parts": {a.uid: 5000}, "categorie": "autre",
        "date": iso(datetime.now(timezone.utc)), "auteur": a.uid})
    verifier("Sarra crée une dépense au nom d'Amine", c, False, det)
    c, det = s.modifier(f"groupes/{g}/depenses/{d1}", {"montant": 1000})
    verifier("Sarra modifie la dépense d'Amine", c, False, det)
    c, det = a.modifier(f"groupes/{g}/depenses/{d1}", {"montant": 30.5})
    verifier("Amine met un montant décimal (non entier)", c, False, det)
    # nettoie la « Fausse dépense » de Sarra pour garder des soldes lisibles
    c2, liste = s.fs("GET", f"groupes/{g}/depenses")
    for doc in liste.get("documents", []):
        if doc["fields"]["libelle"]["stringValue"] == "Fausse dépense":
            c, det = s.fs("DELETE", doc["name"].split("/documents/")[1])
            verifier("Sarra supprime sa propre dépense", c, True, det)

    print("\n4. Remboursements")
    rid = nouvel_id()
    c, det = y.creer(f"groupes/{g}/remboursements", rid, {
        "id": rid, "groupeId": g, "de": y.uid, "a": a.uid, "montant": 1000,
        "auteur": y.uid, "date": iso(datetime.now(timezone.utc))})
    verifier("Youssef rembourse 1,000 DT à Amine", c, True, det)
    rid2 = nouvel_id()
    c, det = y.creer(f"groupes/{g}/remboursements", rid2, {
        "id": rid2, "groupeId": g, "de": y.uid, "a": y.uid, "montant": 1000,
        "auteur": y.uid, "date": iso(datetime.now(timezone.utc))})
    verifier("Youssef se rembourse lui-même", c, False, det)
    c, det = y.modifier(f"groupes/{g}/remboursements/{rid}", {"montant": 9000})
    verifier("Youssef modifie un remboursement enregistré", c, False, det)

    print("\n5. Archivage et départ (groupe secondaire)")
    g2 = creer_groupe(a, "Voyage Djerba (test)")
    for u in (s, y):
        c, det = u.tableau(f"groupes/{g2}", "membres", u.uid, True)
        verifier(f"{u.nom} rejoint « Voyage Djerba »", c, True, det)
    c, det = y.tableau(f"groupes/{g2}", "membres", y.uid, False)
    verifier("Youssef quitte le groupe", c, True, det)
    c, det = y.fs("GET", f"groupes/{g2}/depenses")
    verifier("Youssef (parti) lit encore les dépenses", c, False, det)
    c, det = a.modifier(f"groupes/{g2}", {"archive": True})
    verifier("Amine archive le groupe", c, True, det)
    _, (c, det) = depense(s, g2, "Essence", 20000, s, {a: 10000, s: 10000},
                          "transport", 0)
    verifier("Sarra ajoute une dépense dans un groupe archivé", c, False, det)
    c, det = y.tableau(f"groupes/{g2}", "membres", y.uid, True)
    verifier("Youssef rejoint un groupe archivé", c, False, det)

    total, reussis = len(resultats), sum(resultats)
    print(f"\nBilan : {reussis}/{total} vérifications réussies")
    print(f"""
À vérifier dans l'application (mot de passe : celui passé au script) :
  Groupe « Colocation Tunis (test) », code {g} — 3 dépenses, 1 remboursement
    payé : Amine 30,000 · Sarra 45,000 · Youssef 12,000 (total 87,000 DT)
    soldes attendus : Amine 0,000 · Sarra +16,000 · Youssef -16,000
    remboursement proposé : Youssef doit 16,000 DT à Sarra
  Groupe « Voyage Djerba (test) », code {g2} — archivé, Youssef n'en fait plus partie
""")
    sys.exit(0 if reussis == total else 1)


if __name__ == "__main__":
    main()
