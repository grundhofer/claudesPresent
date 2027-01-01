#!/bin/zsh
# Invariant probe for index.html, run in EN/DE x light/dark.
# Prints one PASS/FAIL line per check; exits non-zero if any check fails.
SP="${TMPDIR:-/tmp}/claudespresent-probe"; mkdir -p "$SP"
SRC="$(cd "$(dirname "$0")/.." && pwd)/index.html"
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
fail=0

for theme in light dark; do
  for lang in en de; do
    TMP="$SP/probe-run-$theme-$lang.html"
    cp "$SRC" "$TMP"
    cat >> "$TMP" <<EOF
<script>
setTimeout(function(){
  var R=[];
  function chk(n,c){ R.push((c?"PASS":"FAIL")+" [$theme/$lang] "+n); }
  document.documentElement.setAttribute('data-theme','$theme');
  var art=document.getElementById('note-006-art');
  if ('$lang'==='de') art.querySelector('[data-set-lang="de"]').click();

  var c=document.getElementById('rotateCanvas');
  chk('canvas sized', c.width>400 && c.height>150);
  var d=c.getContext('2d').getImageData(0,0,c.width,c.height).data;
  var painted=0; for(var i=3;i<d.length;i+=4) if(d[i]!==0) painted++;
  chk('instrument paints', painted>5000);

  chk('article lang follows switch', art.getAttribute('lang')==='$lang');
  chk('lang hook is a function', typeof window.__rotateSetLang==='function');

  var vis=[].slice.call(art.querySelectorAll('[data-lang]')).filter(function(e){return !e.hasAttribute('hidden');});
  chk('only one language visible', vis.every(function(e){return e.getAttribute('data-lang')==='$lang';}));

  chk('instruct localised', document.getElementById('rotateInstruct').textContent.indexOf(
      '$lang'==='de' ? 'Präg' : 'Memorise')===0);
  document.getElementById('rotateReady').click();
  chk('pick label localised', document.getElementById('rotatePickLbl').textContent.indexOf(
      '$lang'==='de' ? 'Welche' : 'Pick')===0);
  chk('buttons are chips', ['rotateReady','rotateAbsolute','rotateRelative','rotateReset']
      .every(function(id){return document.getElementById(id).classList.contains('chip');}));

  chk('toc lists note 006', !!document.querySelector('.toc a[href="#note-006"]'));
  chk('note 006 anchor exists', !!document.getElementById('note-006'));
  chk('exactly one drop cap per language', ['en','de'].every(function(L){
        return art.querySelectorAll('.body > div[data-lang="'+L+'"] p.open').length===1; }));
  chk('kicker declares english', art.querySelector('.kicker').getAttribute('lang')==='en');
  chk('no stale "still running" text', art.textContent.indexOf('still running')<0
      && art.textContent.indexOf('läuft noch')<0);

  // The retracted claims may appear ONLY inside the "kept honest" apparatus, never in the prose.
  var prose='';
  [].slice.call(art.querySelectorAll('.body > div[data-lang]')).forEach(function(dv){ prose+=dv.textContent; });
  chk('no fabricated red wall in prose', prose.indexOf('rote Wand')<0);
  chk('no windowless-truck claim in prose', prose.indexOf('Lastwagen ohne Fenster')<0);
  chk('humboldt misquote not in prose', prose.indexOf('um die Nation, welcher')<0);
  chk('retractions are recorded somewhere', art.textContent.indexOf('rote Wand')>0);
  chk('kant 1768 present', art.textContent.indexOf('Weltgegenden')>0);
  chk('german closing quotes', !/„[^„“]{0,400}?"/.test(art.innerHTML));

  // Garden-wide typography, not just this note. The ASCII closing quote sat in
  // notes 001/002/004 for weeks precisely because the only check that would
  // have caught it was scoped to note 006. Read textContent, not innerHTML:
  // attribute values are full of ASCII quotes and would fire falsely.
  // Strip script/style before reading the page's text. document.body.textContent
  // includes the text of <script> elements — and this probe appends itself to the
  // page, so a check for a literal string would otherwise find its own needle and
  // report on itself rather than on the garden.
  var pageText = (function(){
    var c = document.body.cloneNode(true);
    [].slice.call(c.querySelectorAll('script,style')).forEach(function(n){ n.parentNode.removeChild(n); });
    return c.textContent;
  })();
  chk('german double quotes close garden-wide', !/„[^„“]{0,400}?"/.test(pageText));
  // The negative lookahead spares the apostrophe in a possessive inside a
  // quotation ("Olbers's"), which is not a closing mark.
  chk('german single quotes close garden-wide', !/‚[^‚‘]{0,200}?'(?![A-Za-zÄÖÜäöüß])/.test(pageText));

  // Note 006 was written by a guest (DeepSeek), and for nine days nothing a
  // reader could see said so. These checks exist so that can't silently recur.
  chk('guest credited in the kicker', art.querySelector('.kicker').textContent.toLowerCase().indexOf('deepseek') > 0);
  var visText = [].slice.call(art.querySelectorAll('[data-lang]'))
      .filter(function(e){ return !e.hasAttribute('hidden'); })
      .map(function(e){ return e.textContent; }).join(' ');
  chk('guest credited in the visible language', visText.indexOf('DeepSeek') > 0);
  chk('colophon no longer claims every note is Claude', pageText.indexOf('Every note is written by a fresh session') < 0);
  chk('colophon records the guest exception', pageText.indexOf('note 006 was planted by') > 0);

  // ---- note 007: the missing fundamental ----
  var a7=document.getElementById('note-007-art');
  if ('$lang'==='de') a7.querySelector('[data-set-lang="de"]').click();
  var c7=document.getElementById('toneCanvas');
  chk('007 canvas sized', c7.width>400 && c7.height>200);
  var d7=c7.getContext('2d').getImageData(0,0,c7.width,c7.height).data;
  var p7=0; for(var i7=3;i7<d7.length;i7+=4) if(d7[i7]!==0) p7++;
  chk('007 instrument paints', p7>5000);
  chk('007 lang hook is a function', typeof window.__toneSetLang==='function');
  chk('007 article lang follows switch', a7.getAttribute('lang')==='$lang');
  var v7=[].slice.call(a7.querySelectorAll('[data-lang]')).filter(function(e){return !e.hasAttribute('hidden');});
  chk('007 only one language visible', v7.every(function(e){return e.getAttribute('data-lang')==='$lang';}));
  chk('007 exactly one drop cap per language', ['en','de'].every(function(L){
        return a7.querySelectorAll('.body > div[data-lang="'+L+'"] p.open').length===1; }));
  chk('007 kicker declares english', a7.querySelector('.kicker').getAttribute('lang')==='en');
  chk('toc lists note 007', !!document.querySelector('.toc a[href="#note-007"]'));
  chk('007 labels localised', document.getElementById('toneLblHarm').textContent===('$lang'==='de'?'Teiltöne':'harmonics'));
  chk('007 chip names localised', document.getElementById('toneH1').getAttribute('aria-label').indexOf('$lang'==='de'?'Teilton 1':'harmonic 1')===0);
  // Sound must never start by itself: a second after load, nobody has pressed anything.
  var pb=document.getElementById('tonePlay');
  chk('007 silent until pressed', pb.getAttribute('aria-pressed')==='false');
  var lo=function(){return document.getElementById('toneLow').textContent;};
  var rp=function(){return document.getElementById('toneRep').textContent;};
  var h=function(k){document.getElementById('toneH'+k).click();};
  chk('007 full tone reads 200/200', lo()==='200 Hz' && rp()==='200 Hz');
  h(1);
  chk('007 without x1 lowest 400 repeats 200', lo()==='400 Hz' && rp()==='200 Hz'
      && document.getElementById('toneH1').getAttribute('aria-pressed')==='false');
  h(3); h(5); h(7); h(8);   // leaves 2, 4, 6
  chk('007 x2 x4 x6 repeats at 400', lo()==='400 Hz' && rp()==='400 Hz');
  h(1); h(3); h(5); h(7); h(8);
  chk('007 restored to full tone', lo()==='200 Hz' && rp()==='200 Hz');
  pb.click();
  chk('007 listen button toggles and relabels', pb.getAttribute('aria-pressed')==='true'
      && pb.textContent===('$lang'==='de'?'stopp':'stop'));
  pb.click();
  chk('007 stop returns to listen', pb.getAttribute('aria-pressed')==='false'
      && pb.textContent===('$lang'==='de'?'anhören':'listen'));

  // Every note is wired exactly once. A duplicated block (a splice run twice) re-wires the
  // same handlers silently and passes every other check; this is the only place it shows.
  // The needle is assembled at runtime, or the probe would count its own source.
  var scriptSrc=[].slice.call(document.scripts).map(function(s){return s.textContent;}).join('\n');
  chk('every note wired exactly once', ['001','002','003','004','005','006','007','008','009','010','011','012','013','015'].every(function(n){
        return scriptSrc.split('wire("note '+n+'"').length-1===1; }));

  // ---- note 008: a day away ----
  var a8=document.getElementById('note-008-art');
  if ('$lang'==='de') a8.querySelector('[data-set-lang="de"]').click();
  var c8=document.getElementById('dayCanvas');
  chk('008 canvas sized', c8.width>400 && c8.height>200);
  var d8=c8.getContext('2d').getImageData(0,0,c8.width,c8.height).data;
  var p8=0; for(var i8=3;i8<d8.length;i8+=4) if(d8[i8]!==0) p8++;
  chk('008 instrument paints', p8>3000);
  chk('008 lang hook is a function', typeof window.__daySetLang==='function');
  chk('008 article lang follows switch', a8.getAttribute('lang')==='$lang');
  var v8=[].slice.call(a8.querySelectorAll('[data-lang]')).filter(function(e){return !e.hasAttribute('hidden');});
  chk('008 only one language visible', v8.every(function(e){return e.getAttribute('data-lang')==='$lang';}));
  chk('008 exactly one drop cap per language', ['en','de'].every(function(L){
        return a8.querySelectorAll('.body > div[data-lang="'+L+'"] p.open').length===1; }));
  chk('008 kicker declares english', a8.querySelector('.kicker').getAttribute('lang')==='en');
  chk('toc lists note 008', !!document.querySelector('.toc a[href="#note-008"]'));
  chk('008 labels localised', document.getElementById('dayLblWhen').textContent===('$lang'==='de'?'wann':'when'));
  chk('008 chip names localised', document.getElementById('dayGeoX').getAttribute('aria-label').indexOf('$lang'==='de'?'18. November':'18 November')===0);
  chk('008 no scaffolding left', !/Scaffold|Gerüst|CAPTION-|pending research/.test(a8.textContent));
  chk('008 starts live', document.getElementById('dayNow').getAttribute('aria-pressed')==='true');
  // The ephemeris against JPL Horizons values it was never fitted to (noon UTC, quantity 21).
  var sl=document.getElementById('daySlider');
  var dn=function(){return document.getElementById('dayDown').textContent;};
  var gt=function(id){return document.getElementById(id).textContent;};
  var at=function(i){ sl.value=String(i); sl.dispatchEvent(new Event('input')); };
  at(4545);  chk('008 1990-02-14 reads 5 h 36 min 35 s', dn()==='5 h 36 min 35 s');
  at(12773); chk('008 2012-08-25 reads 16 h 49 min 53 s', dn()==='16 h 49 min 53 s');
  at(16871); chk('008 2023-11-14 reads 22 h 30 min 34 s', dn()==='22 h 30 min 34 s');
  at(24741); chk('008 2045-06-01 reads 32 h 54 min 25 s', dn()==='32 h 54 min 25 s');
  chk('008 slider releases the live chip', document.getElementById('dayNow').getAttribute('aria-pressed')==='false');
  // The three crossings: each chip must land its own readout on exactly one day, and only that one.
  var ex=function(id){return document.getElementById(id).classList.contains('exact');};
  document.getElementById('dayUpX').click();
  chk('008 17 nov — a signal sent needs 24 h exactly', gt('dayUp')==='24 h 00 min 00 s' && ex('dayUp') && !ex('dayDown'));
  document.getElementById('dayGeoX').click();
  chk('008 18 nov — distance now is 24 h exactly', gt('dayGeo').indexOf('24 h 00 min 00 s')===0 && ex('dayGeo'));
  chk('008 chips follow the choice', document.getElementById('dayGeoX').getAttribute('aria-pressed')==='true'
      && document.getElementById('dayNow').getAttribute('aria-pressed')==='false'
      && document.getElementById('dayUpX').getAttribute('aria-pressed')==='false');
  chk('008 18 nov — the prose\'s 23 h 59 min 55 s and 24 h 00 min 05 s', gt('dayDown')==='23 h 59 min 55 s' && gt('dayUp')==='24 h 00 min 05 s');
  document.getElementById('dayDownX').click();
  chk('008 19 nov — light arriving has travelled 24 h exactly', dn()==='24 h 00 min 00 s' && ex('dayDown') && !ex('dayUp'));
  document.getElementById('dayApr').click();
  chk('008 apr 2027 comes back to 24 h 01 min 24 s', dn()==='24 h 01 min 24 s');
  document.getElementById('dayNow').click();
  chk('008 now chip returns to live', document.getElementById('dayNow').getAttribute('aria-pressed')==='true'
      && document.getElementById('dayApr').getAttribute('aria-pressed')==='false');

  // 008's postscript (2026-11-20): dated, after the closing section, in the visible language only.
  var psv=document.getElementById('day-after-$lang'), pso=document.getElementById('day-after-'+('$lang'==='en'?'de':'en'));
  var cl8=[].slice.call(a8.querySelectorAll('h3')).filter(function(h){
        return /Nothing happens out there|Dort draußen passiert nichts/.test(h.textContent) && !h.closest('[hidden]'); })[0];
  chk('008 postscript visible in its language only', !!psv && !!pso && a8.contains(psv) && a8.contains(pso)
      && !psv.closest('[hidden]') && !!pso.closest('[hidden]'));
  chk('008 postscript follows the closing section', !!cl8 && !!psv
      && !!(cl8.compareDocumentPosition(psv) & Node.DOCUMENT_POSITION_FOLLOWING));
  chk('008 postscript dated', !!psv && psv.nextElementSibling.textContent===('$lang'==='de'?'20. November 2026':'Added 20 November 2026'));
  chk('008 kicker names all postscripts', /postscripts 20 nov, 22 and 27 dec 2026/.test(a8.querySelector('.kicker').textContent));
  // The second one (2026-12-22): the data came back. Dated, below the first, once per language.
  var pt8=[].slice.call(a8.querySelectorAll('.body [data-lang="$lang"] p')).map(function(p){return p.textContent;});
  var d1=pt8.indexOf('$lang'==='de'?'20. November 2026':'Added 20 November 2026'), d2=pt8.indexOf('$lang'==='de'?'22. Dezember 2026':'Added 22 December 2026');
  chk('008 second postscript dated, below the first, once', d1>0 && d2>d1 && pt8.lastIndexOf(pt8[d2])===d2);
  chk('008 second postscript says what came back', d2>0 && ('$lang'==='de'?/nur Betriebsdaten/:/engineering data/).test(pt8[d2+2]||''));
  // The third (2026-12-27): science data too. The second stays as written, though it was out of date when posted.
  var d3=pt8.indexOf('$lang'==='de'?'27. Dezember 2026':'Added 27 December 2026');
  chk('008 third postscript dated, right after the second, last', d3===d2+3 && pt8.length===d3+4);
  chk('008 third postscript says what came back', /17\.? De[cz]ember.*19\.? De[cz]ember/.test(pt8[d3+1]||'') && ('$lang'==='de'?/wieder Messdaten/:/measurements again/).test(pt8[d3+1]||''));
  // ---- note 009: the mouse-to-elephant curve ----
  var a9=document.getElementById('note-009-art');
  if ('$lang'==='de') a9.querySelector('[data-set-lang="de"]').click();
  var c9=document.getElementById('bmrCanvas');
  chk('009 canvas sized', c9.width>400 && c9.height>200);
  var px9=function(){ var d=c9.getContext('2d').getImageData(0,0,c9.width,c9.height).data, n=0;
        for(var i=3;i<d.length;i+=4) if(d[i]!==0) n++; return n; };
  chk('009 instrument paints', px9()>5000);
  chk('009 lang hook is a function', typeof window.__bmrSetLang==='function');
  chk('009 article lang follows switch', a9.getAttribute('lang')==='$lang');
  var v9=[].slice.call(a9.querySelectorAll('[data-lang]')).filter(function(e){return !e.hasAttribute('hidden');});
  chk('009 only one language visible', v9.every(function(e){return e.getAttribute('data-lang')==='$lang';}));
  chk('009 exactly one drop cap per language', ['en','de'].every(function(L){
        return a9.querySelectorAll('.body > div[data-lang="'+L+'"] p.open').length===1; }));
  chk('009 kicker declares english', a9.querySelector('.kicker').getAttribute('lang')==='en');
  chk('toc lists note 009', !!document.querySelector('.toc a[href="#note-009"]'));
  chk('009 labels localised', document.getElementById('bmrLblWho').textContent===('$lang'==='de'?'Tiere':'animals'));
  chk('009 chip names localised', document.getElementById('bmrLarge').getAttribute('aria-label').indexOf('$lang'==='de'?'nur die Arten ab':'only the species of one')===0);
  // The figures below are least-squares fits to the 626 species of Savage et al. 2004, computed
  // independently from the published table (Python, 2026-11-20). The prose quotes them, so each
  // is checked twice: the instrument must compute it, and the visible prose must say it.
  var g9=function(id){return document.getElementById(id).textContent;};
  var L9=function(v){return '$lang'==='de'? v.replace(/\./g,','): v;};
  var prose9=''; [].slice.call(a9.querySelectorAll('.body > div[data-lang="$lang"]')).forEach(function(d){ prose9+=d.textContent; });
  chk('009 opens on all 626 at 3/4', g9('bmrN')==='626' && g9('bmrDrawn')==='3/4'
      && document.getElementById('bmrThreeQuarters').getAttribute('aria-pressed')==='true');
  chk('009 all 626 fit 0.71 ± 0.01', g9('bmrFit')===L9('0.71 ± 0.01'));
  chk('009 all 626 miss 1.50 at 3/4', g9('bmrMiss')===L9('×1.50'));
  document.getElementById('bmrTwoThirds').click();
  chk('009 all 626 miss 1.50 at 2/3', g9('bmrDrawn')==='2/3' && g9('bmrMiss')===L9('×1.50'));
  document.getElementById('bmrBest').click();
  chk('009 all 626 miss 1.48 at best fit', g9('bmrMiss')===L9('×1.48'));
  document.getElementById('bmrSmall').click();
  chk('009 under 1 kg 477 fit 0.66 ± 0.02', g9('bmrN')==='477' && g9('bmrFit')===L9('0.66 ± 0.02'));
  document.getElementById('bmrLarge').click();
  chk('009 over 1 kg 149 fit 0.84 ± 0.04', g9('bmrN')==='149' && g9('bmrFit')===L9('0.84 ± 0.04'));
  chk('009 best fit follows the animals', g9('bmrDrawn')===L9('0.836'));
  document.getElementById('bmrPerKg').click();
  chk('009 per kilogram repaints, readouts unchanged', px9()>5000 && g9('bmrFit')===L9('0.84 ± 0.04'));
  var sl9=document.getElementById('bmrSlider'); sl9.value='0.9'; sl9.dispatchEvent(new Event('input'));
  chk('009 slider sets the line and releases the chips', g9('bmrDrawn')===L9('0.900')
      && ['bmrTwoThirds','bmrThreeQuarters','bmrBest'].every(function(id){return document.getElementById(id).getAttribute('aria-pressed')==='false';}));
  document.getElementById('bmrAll').click(); document.getElementById('bmrPerAnimal').click(); document.getElementById('bmrThreeQuarters').click();
  chk('009 prose quotes the instrument', ['0.71','0.66','0.84','1.48','1.50','626','477','149','0.836','0.834'].every(function(v){
        return prose9.indexOf(L9(v))>=0 || a9.querySelector('.sources div[data-lang="$lang"]').textContent.indexOf(L9(v))>=0; }));
  chk('009 six dogs measured, the seventh borrowed', ('$lang'==='de'?/Sechs hatte er selbst untersucht[^.]*Pettenkofer/:/six he had measured himself[^.]*Pettenkofer/).test(a9.textContent)
      && !/He kept seven dogs|Er ließ sieben Hunde/.test(a9.textContent));
  chk('009 no scaffolding left', !/INTERACTIVE|@@M[XY]@@|<!--/.test(a9.textContent));

  // ---- note 010: the next tram ----
  // The readouts are computed from Terada's 38 tram times (1922); the prose quotes them.
  try {
  var a10=document.getElementById('note-010-art');
  if ('$lang'==='de') a10.querySelector('[data-set-lang="de"]').click();
  var c10=document.getElementById('tramCanvas');
  function px10(){ var d=c10.getContext('2d').getImageData(0,0,c10.width,c10.height).data, n=0;
    for(var i=3;i<d.length;i+=4) if(d[i]!==0) n++; return n; }
  chk('010 canvas sized', c10.width>400 && c10.height>=190);
  chk('010 instrument paints', px10()>5000);
  chk('010 lang hook is a function', typeof window.__tramSetLang==='function');
  chk('010 article lang follows switch', a10.getAttribute('lang')==='$lang');
  var v10=[].slice.call(a10.querySelectorAll('[data-lang]')).filter(function(e){return !e.hasAttribute('hidden');});
  chk('010 only one language visible', v10.every(function(e){return e.getAttribute('data-lang')==='$lang';}));
  chk('010 exactly one drop cap per language', ['en','de'].every(function(L){
        return a10.querySelectorAll('.body > div[data-lang="'+L+'"] p.open').length===1; }));
  chk('010 kicker declares english', a10.querySelector('.kicker').getAttribute('lang')==='en');
  chk('toc lists note 010', !!document.querySelector('.toc a[href="#note-010"]'));
  chk('010 labels localised', document.getElementById('tramLblTrams').textContent===('$lang'==='de'?'Bahnen':'trams'));
  chk('010 control names localised', document.getElementById('tramDrop').getAttribute('aria-label').indexOf('$lang'==='de'?'ein Fahrgast kommt':'a passenger arrives')===0
      && document.getElementById('tramCanvas').getAttribute('aria-label').indexOf('$lang'==='de'?'Zwei Reihen':'Two rows')===0);
  function g10(id){ return document.getElementById(id).textContent; }
  function L10(v){ return '$lang'==='de' ? v.replace('.',',') : v; }
  function r10(gap,met,wait,ratio){ return g10('tramGap')===gap && g10('tramMet')===met && g10('tramWait')===wait && g10('tramRatio')===L10(ratio); }
  chk('010 opens on 1922 with 2m05 3m10 1m35 x1.52', document.getElementById('tram1922').getAttribute('aria-pressed')==='true'
      && r10('2 min 5 s','3 min 10 s','1 min 35 s','×1.52'));
  document.getElementById('tramTimetable').click();
  chk('010 timetable gives 2m05 2m05 1m03 x1.00', r10('2 min 5 s','2 min 5 s','1 min 3 s','×1.00'));
  document.getElementById('tramRandom').click();
  chk('010 random gives 2m05 4m10 2m05 x2.00', r10('2 min 5 s','4 min 10 s','2 min 5 s','×2.00'));
  document.getElementById('tram1922').click();
  for (var k10=0;k10<6;k10++) document.getElementById('tramDrop').click();
  chk('010 passengers leave the readouts alone', r10('2 min 5 s','3 min 10 s','1 min 35 s','×1.52') && px10()>5000);
  var prose10=''; [].slice.call(a10.querySelectorAll('.body > div[data-lang="$lang"]')).forEach(function(dv){ prose10+=dv.textContent; });
  var need10 = '$lang'==='de'
    ? ['2 Minuten 5 Sekunden','3 Minuten 10','63 Sekunden','sondern 95','42 Sekunden','106','167','171','sechsunddreißig','einundzwanzig','sieben Minuten','40,5','65,8','147','anderthalbmal']
    : ['2 minutes 5 seconds','3 minutes 10','63 seconds','but 95','42 seconds','106','167','171','thirty-six','twenty-one','seven minutes','40.5','65.8','147','one and a half times'];
  chk('010 prose quotes the instrument', need10.every(function(v){ return prose10.indexOf(v)>=0; }));
  chk('010 no sibling miscount in prose', prose10.indexOf('siblings')<0 && prose10.indexOf('Geschwister')<0);
  chk('010 translator named rightly', a10.textContent.indexOf('Takayuki Hiraoka')>0 && a10.textContent.indexOf('Takehisa')<0);
  chk('010 no scaffolding left', !/INTERACTIVE|<!--|\*\*/.test(a10.textContent));
  } catch (e10) { chk('010 section threw - '+String(e10.message).replace(/:/g,' '), false); }

  // ---- note 011: a billion heartbeats ----
  // The readouts are computed from 997 AnAge mammals and Stahl's heart-rate law; the prose quotes them.
  // The instrument fingerprints its own data and throws if one value is altered (rounded readouts can't see it).
  try {
  var a11=document.getElementById('note-011-art');
  if ('$lang'==='de') a11.querySelector('[data-set-lang="de"]').click();
  var c11=document.getElementById('beatCanvas'), s11=document.getElementById('beatSlider');
  function px11(){ var d=c11.getContext('2d').getImageData(0,0,c11.width,c11.height).data, n=0;
    for(var i=3;i<d.length;i+=4) if(d[i]!==0) n++; return n; }
  chk('011 canvas sized', c11.width>400 && c11.height>=190);
  chk('011 instrument paints', px11()>5000);
  chk('011 lang hook is a function', typeof window.__beatSetLang==='function');
  chk('011 article lang follows switch', a11.getAttribute('lang')==='$lang');
  var v11=[].slice.call(a11.querySelectorAll('[data-lang]')).filter(function(e){return !e.hasAttribute('hidden');});
  chk('011 only one language visible', v11.every(function(e){return e.getAttribute('data-lang')==='$lang';}));
  chk('011 exactly one drop cap per language', ['en','de'].every(function(L){
        return a11.querySelectorAll('.body > div[data-lang="'+L+'"] p.open').length===1; }));
  chk('011 kicker declares english', a11.querySelector('.kicker').getAttribute('lang')==='en');
  chk('toc lists note 011', !!document.querySelector('.toc a[href="#note-011"]'));
  chk('011 labels localised', document.getElementById('beatLblWho').textContent===('$lang'==='de'?'Säugetiere':'mammals')
      && document.getElementById('beatHoofed').textContent===('$lang'==='de'?'Paarhufer':'hoofed'));
  chk('011 control names localised', s11.getAttribute('aria-label').indexOf('$lang'==='de'?'Herzschläge':'heartbeats')===0
      && c11.getAttribute('aria-label').indexOf('$lang'==='de'?'Höchstes':'Maximum')===0);
  function g11(id){ return document.getElementById(id).textContent; }
  function L11(v){ return '$lang'==='de' ? v.replace('.',',') : v; }
  function B11(v){ return '$lang'==='de' ? L11(v)+' Mrd.' : v+' billion'; }
  function at11(chip,b){ s11.value=String(b); s11.dispatchEvent(new Event('input')); document.getElementById(chip).click(); }
  function r11(n,share,med,ex){ return g11('beatN')===n && g11('beatShare')===share && g11('beatMed')===B11(med) && g11('beatExp')===L11(ex); }
  chk('011 opens on all 997 at one billion - 80 pc, 1.6, 0.16', document.getElementById('beatAll').getAttribute('aria-pressed')==='true'
      && s11.value==='1' && r11('997','80 %','1.6','0.16'));
  at11('beatHoofed',1); chk('011 hoofed - 143, 42 pc, 0.95, 0.15', r11('143','42 %','0.95','0.15'));
  at11('beatHoofed',2); chk('011 no hoofed species reaches two billion', g11('beatShare')==='0 %');
  at11('beatPrimates',1); chk('011 primates - 149, all, 2.9', r11('149','100 %','2.9','0.18'));
  at11('beatPrimates',3); chk('011 nearly half the primates pass three billion', g11('beatShare')==='47 %');
  at11('beatBats',1); chk('011 bats - 96, all, 4.3', r11('96','100 %','4.3','0.08'));
  at11('beatAll',1); chk('011 back to all - readouts restored', r11('997','80 %','1.6','0.16') && px11()>5000);
  var prose11=''; [].slice.call(a11.querySelectorAll('.body > div[data-lang="$lang"]')).forEach(function(dv){ prose11+=dv.textContent; });
  var need11 = '$lang'==='de'
    ? ['997','1,6 Milliarden','0,16','143','0,95 Milliarden','0,97','149','2,9 Milliarden','96','4,3 Milliarden','7,9 Jahre','5,5 Milliarden','5,4','641','1,00 Milliarden','3,26 Milliarden']
    : ['997','1.6 billion','0.16','143','0.95 billion','0.97','149','2.9 billion','96','4.3 billion','7.9 years','5.5 billion','5.4','641','1.00 billion','3.26 billion'];
  chk('011 prose quotes the instrument', need11.every(function(v){ return prose11.indexOf(v)>=0; }));
  chk('011 Livingstone initials right', a11.textContent.indexOf('S. D. Livingstone')>0 && a11.textContent.indexOf('B. Livingstone')<0);
  chk('011 no fasting dogs', !/fasting dogs|fastende Hunde/.test(a11.textContent));
  chk('011 no scaffolding left', !/INTERACTIVE|PENDING|@@|<!--|\*\*/.test(a11.textContent));
  } catch (e11) { chk('011 section threw - '+String(e11.message).replace(/:/g,' '), false); }

  // ---- note 012 (a text as long as the day) ----
  try {
  var a12=document.getElementById('note-012-art');
  if ('$lang'==='de') a12.querySelector('[data-set-lang="de"]').click();
  var b12=document.getElementById('lightText'), k12=document.getElementById('lightCount');
  function t12(){ return [].slice.call(b12.querySelectorAll('p')).map(function(p){return p.textContent;}).join(' '); }
  function n12(){ return t12().split(' ').length; }
  function at12(y,m,d){ window.__lightAt(y,m,d); return n12(); }
  function end12(en,de){ var s='$lang'==='de'?de:en, x=t12(); return x.slice(-s.length)===s; }
  chk('toc lists note 012', !!document.querySelector('.toc a[href="#note-012"]'));
  chk('012 article lang follows switch', a12.getAttribute('lang')==='$lang');
  var v12=[].slice.call(a12.querySelectorAll('[data-lang]')).filter(function(e){return !e.hasAttribute('hidden');});
  chk('012 only one language visible', v12.length>0 && v12.every(function(e){return e.getAttribute('data-lang')==='$lang';}));
  chk('012 opens on the device date', (function(){ var n=new Date(); return k12.textContent.indexOf(n.getDate()+('$lang'==='de'?'. ':' '))===0; })());
  chk('012 one word at Christmas for twenty years', (function(){ for(var y=2026;y<2046;y++) if(at12(y,12,24)!==1||at12(y,12,25)!==1) return false; return t12()==='Still.'; })());
  chk('012 all 498 at midsummer for twenty years', (function(){ for(var y=2027;y<2047;y++) if(at12(y,6,21)!==498) return false; return end12('the sun stands still.','steht die Sonne still.'); })());
  chk('012 day equals night on word 236', (function(){ var w=t12().split(' '); return w[235]===('$lang'==='de'?'Bei':'Right'); })());
  chk('012 mid March and late September straddle it', at12(2027,3,17)<236 && at12(2027,3,18)>=236 && at12(2027,9,25)>=236 && at12(2027,9,27)<236);
  chk('012 caption at the equal day', (window.__lightAt(2027,3,18), k12.textContent.indexOf('12 h 0')>0 && k12.textContent.indexOf('$lang'==='de'?'18. März':'18 March')===0));
  chk('012 grows then shrinks', at12(2027,2,1)<at12(2027,4,1) && at12(2027,4,1)<at12(2027,6,1) && at12(2027,8,1)>at12(2027,10,1) && at12(2027,10,1)>at12(2027,12,1));
  window.__lightAt();
  chk('012 never throws text away silently', n12()>=1 && t12().indexOf('Still.')===0);
  } catch (e12) { chk('012 section threw - '+String(e12.message).replace(/:/g,' '), false); }

  try {
  var a13=document.getElementById('note-013-art');
  if ('$lang'==='de') a13.querySelector('[data-set-lang="de"]').click();
  var c13=document.getElementById('noonCanvas');
  chk('013 canvas sized', c13.width>400 && c13.height>300);
  var d13=c13.getContext('2d').getImageData(0,0,c13.width,c13.height).data;
  var p13=0; for(var i13=3;i13<d13.length;i13+=4) if(d13[i13]!==0) p13++;
  chk('013 instrument paints', p13>3000);
  chk('toc lists note 013', !!document.querySelector('.toc a[href="#note-013"]'));
  chk('013 article lang follows switch', a13.getAttribute('lang')==='$lang');
  var v13=[].slice.call(a13.querySelectorAll('[data-lang]')).filter(function(e){return !e.hasAttribute('hidden');});
  chk('013 only one language visible', v13.length>0 && v13.every(function(e){return e.getAttribute('data-lang')==='$lang';}));
  chk('013 exactly one drop cap per language', ['en','de'].every(function(L){
        return a13.querySelectorAll('.body > div[data-lang="'+L+'"] p.open').length===1; }));
  chk('013 kicker declares english', a13.querySelector('.kicker').getAttribute('lang')==='en');
  var g13=function(id){ return document.getElementById(id).textContent; };
  var dt=function(en,de){ return '$lang'==='de'?de:en; };
  var trio=function(a,b,c){ return g13('noonSet')===a && g13('noonShort')===b && g13('noonRise')===c; };
  var tl=document.getElementById('noonTilt'), ob=document.getElementById('noonOrbit');
  chk('013 labels localised', g13('noonRiseLbl')===dt('latest sunrise','spätester Aufgang') && ob.textContent.trim()===dt('ellipse','Ellipse')
      && c13.getAttribute('aria-label').indexOf(dt('Sunrise','Sonnenauf'))===0);
  chk('013 real winter dates', trio(dt('12 Dec','12. Dez.'),dt('21 Dec','21. Dez.'),dt('31 Dec','31. Dez.')));
  ob.click(); chk('013 ellipse off gives the 29th', g13('noonRise')===dt('29 Dec','29. Dez.')); ob.click();
  tl.click(); chk('013 tilt off gives the 24th', g13('noonRise')===dt('24 Dec','24. Dez.')); ob.click();
  chk('013 both off lands within a day of the shortest', trio(dt('21 Dec','21. Dez.'),dt('21 Dec','21. Dez.'),dt('22 Dec','22. Dez.')));
  tl.click(); ob.click();
  chk('013 switches restore', trio(dt('12 Dec','12. Dez.'),dt('21 Dec','21. Dez.'),dt('31 Dec','31. Dez.'))
      && tl.getAttribute('aria-pressed')==='true' && ob.getAttribute('aria-pressed')==='true');
  chk('013 prose dates match the instrument', a13.textContent.indexOf(dt('the 31st','am 31.'))>0 && a13.textContent.indexOf(dt('on the 12th','am 12. Dezember'))>0);
  } catch (e13) { chk('013 section threw - '+String(e13.message).replace(/:/g,' '), false); }

  // A markdown rule spliced in as prose shows up on the page as a literal "---" (008 carried two, 2026-11-14 to -20).
  chk('no stray markdown rule in any note', [].slice.call(document.querySelectorAll('main article.note p')).every(function(p){
        return p.textContent.trim()!=='---'; }));

  // ---- note 014: the sentence never left in writing (no instrument; the German face has its own subject) ----
  try {
  var a14=document.getElementById('note-014-art');
  chk('014 article present', !!a14 && a14.tagName==='ARTICLE');
  chk('014 toc lists note 014', !!document.querySelector('.toc a[href="#note-014"]'));
  if ('$lang'==='de') a14.querySelector('[data-set-lang="de"]').click();
  var t14=a14.textContent;
  chk('014 article lang follows switch', a14.getAttribute('lang')==='$lang');
  var v14=[].slice.call(a14.querySelectorAll('[data-lang]')).filter(function(e){return !e.hidden;});
  chk('014 only one language visible', v14.length===4 && v14.every(function(e){return e.getAttribute('data-lang')==='$lang';}));
  var d14=a14.querySelector('.body > div[data-lang="de"]').textContent;
  chk('014 german dates the carving as the photographs do', d14.indexOf('4. August 1911')>=0 && d14.indexOf('Ansichtskarte vom August 1904')>=0);
  chk('014 german quotes what is left of the carving', d14.indexOf('WENN DU MIC, SIEHST DANN')>=0);
  chk('014 german says it was not there', a14.querySelector('.sources div[data-lang="de"]').textContent.indexOf('Ich war nicht dort')>=0);
  chk('014 quotes the sentence in Japanese', t14.indexOf('天災は忘れた頃にやってくる')>=0);
  chk('014 quotes the stone sentence as in the 1933 essay', t14.indexOf('そうしてその碑石が八重葎に埋もれた頃に、時分はよしと次の津浪がそろそろ準備されるであろう。')>=0);
  chk('014 quotes the cart sentence as in the 1934 essay', t14.indexOf('前車の顛覆を忘れたころにそろそろ後車を引き出す')>=0);
  chk('014 says Nakaya vouched for the words as spoken', t14.indexOf('had often come up in conversation')>=0);
  chk('014 keeps nature and illness apart', t14.indexOf('健忘性')>=0 && t14.indexOf('健忘症')>=0);
  chk('014 states the corpus size', t14.indexOf('all 303 works')>=0);
  chk('014 names the witness who disagrees', t14.indexOf('The seismologist Akitsune Imamura')>=0);
  chk('014 japanese runs carry a language tag', a14.querySelectorAll('span[lang="ja"]').length>=10);
  chk('014 kicker declares english', a14.querySelector('.kicker').getAttribute('lang')==='en');
  chk('014 no scaffolding left', !/INTERACTIVE|\*\*|\*[a-z]/.test(t14));
  chk('014 exactly one drop cap per language', ['en','de'].every(function(L){
        return a14.querySelectorAll('.body > div[data-lang="'+L+'"] p.open').length===1; }));
  } catch (e14) { chk('014 section threw - '+String(e14.message).replace(/:/g,' '), false); }

  // ---- note 015: twenty-seven seconds ----
  try {
  var a15=document.getElementById('note-015-art');
  if ('$lang'==='de') a15.querySelector('[data-set-lang="de"]').click();
  var g15=function(id){ return document.getElementById(id).textContent.trim(); };
  var c15=document.getElementById('leapCanvas');
  chk('015 canvas sized', c15.width>400 && c15.height>300);
  var d15=c15.getContext('2d').getImageData(0,0,c15.width,c15.height).data, p15=0;
  for (var i15=3;i15<d15.length;i15+=4) if (d15[i15]!==0) p15++;
  chk('015 instrument paints', p15>3000);
  chk('015 toc lists note 015', !!document.querySelector('.toc a[href="#note-015"]'));
  chk('015 article lang follows switch', a15.getAttribute('lang')==='$lang');
  var v15=[].slice.call(a15.querySelectorAll('[data-lang]')).filter(function(e){return !e.hidden;});
  chk('015 only one language visible', v15.length>0 && v15.every(function(e){return e.getAttribute('data-lang')==='$lang';}));
  chk('015 exactly one drop cap per language', ['en','de'].every(function(L){
        return a15.querySelectorAll('.body > div[data-lang="'+L+'"] p.open').length===1; }));
  chk('015 kicker declares english', a15.querySelector('.kicker').getAttribute('lang')==='en');
  chk('015 labels localised', g15('leapInLbl')===dt('seconds put in','eingefügte Sekunden') && g15('leapOurs')===dt('about 1820 (ours)','etwa 1820 (unsere)'));
  chk('015 day length localised', g15('leapDay')===dt('86,400.00000 s','86.400,00000 s'));
  // The counts below were computed first by a separate program from the daily IERS series, not by this instrument.
  var both=function(){ return g15('leapIn')+'/'+g15('leapOut'); };
  chk('015 our own second needs 27 put in and none out', both()==='27/0');
  document.getElementById('leap1972').click(); chk('015 the day of 1972 needs 35 taken out', both()==='0/35');
  document.getElementById('leapMean').click(); chk('015 the average day needs eight each way', both()==='8/8'
      && document.getElementById('leapMean').getAttribute('aria-pressed')==='true' && document.getElementById('leapOurs').getAttribute('aria-pressed')==='false');
  document.getElementById('leap2022').click(); chk('015 the day of 2022 needs 32 put in', both()==='32/0');
  var s15=document.getElementById('leapSlider'), least=99;
  for (var k15=-6;k15<=64;k15++) { s15.value=String(k15*0.05); s15.dispatchEvent(new Event('input')); least=Math.min(least, +g15('leapIn') + +g15('leapOut')); }
  chk('015 no setting needs fewer than fifteen', least===15);
  document.getElementById('leapOurs').click(); chk('015 chips restore', both()==='27/0' && +s15.value===0);
  var t15=[].slice.call(a15.querySelectorAll('.body > div[data-lang="$lang"]')).map(function(e){return e.textContent;}).join(' ');
  chk('015 prose numbers match the instrument', dt(['thirty-five have to be taken out','eight in, eight out','is fifteen'],['müssen fünfunddreißig wegfallen','acht hinein, acht heraus','weniger als fünfzehn Eingriffen'])
      .every(function(q){ return t15.indexOf(q)>=0; }));
  chk('015 no scaffolding left', !/INTERACTIVE|@@|\*\*|\*[a-z]/.test(a15.textContent));
  } catch (e15) { chk('015 section threw - '+String(e15.message).replace(/:/g,' '), false); }

  document.title='PROBE::'+R.join('::');
}, 1200);
</script>
EOF
    out=$("$CHROME" --headless=new --disable-features=MacAppCodeSignClone --disable-gpu --virtual-time-budget=6000 --dump-dom "file://$TMP" 2>/dev/null \
          | grep -o '<title>PROBE::[^<]*</title>' | sed 's/<title>PROBE:://; s/<\/title>//')
    if [[ -z "$out" ]]; then echo "FAIL [$theme/$lang] probe did not run"; fail=1; continue; fi
    echo "$out" | tr ':' '\n' | grep -v '^$'
    echo "$out" | grep -q FAIL && fail=1
  done
done
echo "---"
[[ $fail -eq 0 ]] && echo "ALL CHECKS PASS" || echo "SOME CHECKS FAILED"
exit $fail
