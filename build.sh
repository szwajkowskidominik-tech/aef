#!/bin/sh
set -eu
BASE='https://headless-wugkmxmqtfx-szwajkowskidominik-1412.wix-site-host.com'
mkdir -p public/js/wix
for f in index.html dziekujemy.html robots.txt js/aef-forms.js js/wix/address-templates.generated.js js/wix/client.js js/wix/config.js js/wix/form-store.js js/wix/forms-address-core.js js/wix/forms-core.js js/wix/forms-types.js js/wix/forms.js js/wix/media.js js/wix/rich-content.js js/wix/submissions-core.js js/wix/submissions.js; do
  curl --fail --silent --show-error --location --retry 3 "$BASE/$f" -o "public/$f"
  test -s "public/$f"
done
grep -q 'Akademia Edukacji Farmaceutycznej' public/index.html
echo "AEF: all 16 public files downloaded and verified."


python3 - <<'PY'
from pathlib import Path
import re
p=Path('public/index.html')
h=p.read_text(encoding='utf-8')
def replace_once(a,b):
    global h
    if h.count(a)!=1: raise RuntimeError('Expected exactly one HTML marker: '+a[:90])
    h=h.replace(a,b,1)
policy='''<section class="privacy" id="prywatnosc"><div class="wrap"><p class="eyebrow">Dane osobowe</p><h2>Informacja o prywatności</h2><p><strong>Administrator:</strong> BIZNES ATUT BIS Dominik Szwajkowski, prowadzący Akademię Edukacji Farmaceutycznej (AEF). Kontakt w sprawach danych osobowych: <a href="mailto:szwajkowski.dominik@gmail.com">szwajkowski.dominik@gmail.com</a>.</p><p><strong>Zapytania i kontakt.</strong> Adres e-mail, wybrany temat oraz treść wiadomości przetwarzamy w celu odpowiedzi i obsługi zapytania (art. 6 ust. 1 lit. b RODO, jeśli dotyczy działań przed zawarciem umowy na żądanie osoby, albo lit. f – uzasadniony interes administratora polegający na prowadzeniu korespondencji i obsłudze współpracy). Dane nie są podstawą do wysyłania newslettera bez zgody. Nie należy przesyłać danych pacjentów ani danych o zdrowiu.</p><p><strong>Newsletter.</strong> Dane zgłoszeniowe, preferencje tematyczne i treść zgody służą obsłudze zgłoszenia i, po potwierdzeniu adresu, wysyłaniu materiałów edukacyjnych oraz informacji handlowych na podstawie dobrowolnej zgody (art. 6 ust. 1 lit. a RODO oraz art. 398 Prawa komunikacji elektronicznej). Zgłoszenie jest rejestrowane w kolejce oczekującej; nie oznacza jeszcze potwierdzenia subskrypcji. Zgodę można wycofać w każdej chwili przez e-mail do administratora, a po uruchomieniu wysyłki również przez link rezygnacji w wiadomości, bez wpływu na zgodność wcześniejszego przetwarzania z prawem.</p><p><strong>Odbiorcy i przechowywanie.</strong> Wix zapewnia obsługę formularzy i zaplecze kontaktowe, a Render hosting witryny. Dostawcy i ich podwykonawcy mogą przetwarzać dane techniczne, w tym adres IP; dane mogą być przekazywane poza EOG na podstawie decyzji stwierdzających odpowiedni stopień ochrony lub standardowych klauzul umownych i właściwych zabezpieczeń. Informacje o zabezpieczeniach można uzyskać u administratora. Zapytania przechowujemy przez okres potrzebny do ich obsługi, a gdy jest to niezbędne – przez okres wymagany przepisami lub do upływu właściwych terminów przedawnienia roszczeń. Dane newslettera przechowujemy do wycofania zgody albo zakończenia obsługi zgłoszenia; dowody zgody mogą być zachowane przez okres niezbędny do rozliczalności i obrony roszczeń.</p><p><strong>Prawa.</strong> Przysługuje prawo dostępu, sprostowania, usunięcia i ograniczenia przetwarzania, a w przypadkach przewidzianych RODO również przenoszenia danych, sprzeciwu wobec przetwarzania opartego na uzasadnionym interesie i wycofania zgody. Można wnieść skargę do Prezesa UODO (<a href="https://uodo.gov.pl/">uodo.gov.pl</a>). Podanie danych jest dobrowolne, ale niezbędne do odpowiedzi lub obsługi zgłoszenia. Nie stosujemy zautomatyzowanego podejmowania decyzji wywołującego skutki prawne wobec osób korzystających z formularzy.</p><p><strong>Techniczne przechowywanie danych.</strong> Formularze Wix wykorzystują niezbędny identyfikator sesji odwiedzającego w pamięci przeglądarki do obsługi zgłoszeń. Nie wprowadzono reklamowych ani analitycznych mechanizmów śledzenia.</p></div></section>'''
h,n=re.subn(r'<section class="privacy" id="prywatnosc">.*?</section>',lambda _:policy,h,count=1,flags=re.S)
assert n==1
h=h.replace('kontakt@akademia-edukacji-farmaceutycznej.pl','szwajkowski.dominik@gmail.com')
h=h.replace('const CONFIG={formsEnabled:false,newsletterUrl:""}','const CONFIG={formsEnabled:true,newsletterUrl:""}')
h=h.replace('Witryna AEF została uruchomiona. Formularze zostaną udostępnione po zakończeniu konfiguracji.','Formularze AEF są dostępne.')
h=h.replace('Co dwa tygodnie: autorskie pytania, omówienia, informacje o publikacjach oraz aktualności i oferty edukacyjne AEF.','Planowany newsletter co dwa tygodnie: autorskie pytania, omówienia, informacje o publikacjach oraz aktualności i oferty edukacyjne AEF. Zgłoszenia są przyjmowane; wysyłka rozpocznie się po potwierdzeniu subskrypcji.')
def safe_form(m):
    s=m.group(0)
    s=re.sub(r'<(input|select|textarea|button)(?=[\s>])(?![^>]*\bdisabled\b)',r'<\1 disabled',s)
    s=s.replace('<p class="status" role="status" aria-live="polite"></p>','<p class="status" role="status" aria-live="polite">Ładowanie formularza… Jeśli nie jest dostępny, napisz na <a href="mailto:szwajkowski.dominik@gmail.com">adres kontaktowy AEF</a>.</p>')
    return s
h,n=re.subn(r'<form data-aef-form="[^"]+"[^>]*>.*?</form>',safe_form,h,flags=re.S)
assert n==3
p.write_text(h,encoding='utf-8')
p=Path('public/js/aef-forms.js')
s=p.read_text(encoding='utf-8')
old='const ACTIVE = { med09: false, kontakt: false, newsletter: false };'
assert old in s
s=s.replace(old,'const ACTIVE = { med09: true, kontakt: true, newsletter: true };')
s=s.replace('Dziękujemy za zgłoszenie.','Dziękujemy za zgłoszenie.')
s=s.replace('esc(s.outcome.message || "Dziękujemy za zgłoszenie.")','esc(name === "newsletter" ? "Dziękujemy. Zgłoszenie do newslettera zostało zapisane. Nie jest to jeszcze potwierdzona subskrypcja; wysyłka nastąpi po potwierdzeniu adresu." : (s.outcome.message || "Dziękujemy za zgłoszenie. Skontaktujemy się na podany adres e-mail."))')
s=s.replace('esc(f.label)','esc(f.target === "zgoda_newsletter" ? "Wyrażam zgodę na przesyłanie przez AEF newslettera, informacji edukacyjnych i handlowych na mój adres e-mail po potwierdzeniu subskrypcji. Zgodę można wycofać w każdej chwili." : f.label)')
s=s.replace('esc(s.form.submitText || "Wyślij")','esc(name === "newsletter" ? "Zgłoś chęć subskrypcji" : name === "med09" ? "Wyślij zapytanie o ofertę" : "Wyślij zapytanie")')
p.write_text(s,encoding='utf-8')
assert 'newsletter: true' in s
assert 'Wersja przedwdrożeniowa' not in h
print('AEF: all three frontend forms enabled; privacy and real contact updated.')
PY
printf '%s\n' '{"type":"module"}' > public/js/wix/package.json
node --input-type=module <<'JS'
import { getForm } from './public/js/wix/forms.js';
for(const [id,name,count] of [
['aeee90aa-a346-4e96-b4d2-4c0692d7e538','MED.09',2],
['6e1d3c77-6249-4453-8db0-ea52b9d37373','Kontakt',3],
['2e21f2e0-bebf-4622-8c02-626a536cb548','Newsletter',3]]) {
 const form=await getForm(id);
 if(!form || !Array.isArray(form.fields) || form.fields.length!==count) throw new Error('Invalid public form: '+name);
 console.log('AEF: anonymous schema OK: '+name+' ('+form.fields.length+' fields)');
}
JS

rm -f public/js/wix/package.json


# Approved round AEF logo, uploaded from the user's exact attachment 4649.png.
curl --fail --silent --show-error --location --retry 3 'https://static.wixstatic.com/media/9f9a46_9ef29908b853426b84aa826dd4e0eb00~mv2.png' -o public/aef-logo-full.png
python3 - <<'PY'
from pathlib import Path
import re
p=Path('public/index.html')
before=p.read_text(encoding='utf-8')
asset=Path('public/aef-logo-full.png').read_bytes()
assert len(asset)>1024 and asset[:8]==bytes.fromhex('89504e470d0a1a0a') and asset[25]==6, 'Invalid uploaded logo'
pattern=r'<div class="hero-art" aria-hidden="true"><img src="[^"]+" alt=""><span>AEF</span></div>'
new='<div class="hero-art"><img src="/aef-logo-full.png" alt="Akademia Edukacji Farmaceutycznej – logo okrągłe" width="1398" height="1398"></div>'
h,n=re.subn(pattern,lambda _:new,before)
assert n==1, 'Expected exactly one old circular emblem'
css='<style>.hero-art{background:none;border:0;min-height:0;aspect-ratio:1;overflow:visible}.hero-art img{position:static;display:block;width:100%;height:auto;max-height:none;object-fit:contain;clip-path:none;border-radius:0;max-width:100%;margin:0}@media(max-width:850px){.hero-art{width:280px;min-height:0;max-width:100%}}@media(max-width:480px){.hero-art{width:240px;min-height:0}}</style>'
assert h.count('</head>')==1
h=h.replace('</head>',css+'</head>',1)
forms=lambda s:re.findall(r'<form\b[^>]*>[\s\S]*?</form>',s)
assert len(forms(before))==3 and forms(before)==forms(h), 'Form content changed'
assert h.count('src="/aef-logo-full.png"')==1
p.write_text(h,encoding='utf-8')
assert 'clip-path:circle(45.2%' not in h
assert 'border-radius:0;max-width:100%;margin:0' in h
print('AEF: complete original seal with transparent exterior, PNG alpha verified, no CSS cropping; all three form blocks unchanged.')
PY
