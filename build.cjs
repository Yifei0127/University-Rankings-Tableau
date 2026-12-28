const fs=require('node:fs'),assert=require('node:assert/strict'),{DatabaseSync}=require('node:sqlite');
const db=new DatabaseSync(':memory:');
db.exec('CREATE TABLE campus(School TEXT,Edition INTEGER,Students INTEGER,Ratio REAL,Intl INTEGER,PRIMARY KEY(School,Edition)) STRICT');
const put=db.prepare('INSERT INTO campus VALUES(?,?,?,?,?)');
for(const line of fs.readFileSync('us.tsv','utf8').trim().split(/\r?\n/).slice(1)) put.run(...line.split('\t'));
db.exec(fs.readFileSync('cohort.sql','utf8'));
const all=q=>db.prepare(q).all(), med=(rows,k)=>{const v=rows.map(r=>r[k]).sort((a,b)=>a-b);return (v[Math.floor(v.length/2)]+v[Math.floor((v.length-1)/2)])/2};
const fields=['Focus','Base','Band','View','School','Grouping','Edition','Growth','Shift','IntlChange','StartSize','EndSize','StartRatio','EndRatio','Position','CountPeers','Faster','CAGR','IntlAdded','Reports','Students','Ratio','Intl','Direction'];
const quote=v=>typeof v==='string'?'"'+v.replaceAll('"','""')+'"':v==null?'':Math.round(v*1e7)/1e7;
const output=[fields.join(',')],add=r=>output.push(fields.map(f=>quote(r[f])).join(','));
let audit=[];
for(const key of all('SELECT DISTINCT Focus,Base,Band FROM matched ORDER BY Focus,Base,Band')){
 const {Focus,Base,Band}=key;
 const read=v=>db.prepare('SELECT * FROM '+v+' WHERE Focus=? AND Base=? AND Band=? ORDER BY School').all(Focus,Base,Band);
 const m=read('matched'),a=m.find(x=>x.Grouping==='Selected'),p=m.filter(x=>x.Grouping==='Peer'),ts=read('trajectories');
 assert(a&&p.length>0);
 const Faster=p.filter(x=>x.Growth>a.Growth).length;
 const common={...key,CountPeers:p.length,Faster};
 const complete=p.filter(x=>x.Reports===2027-Base);
 const summary={...common,Growth:a.Growth,PeerGrowth:med(p,'Growth'),Shift:a.Shift,PeerShift:med(p,'Shift'),IntlChange:a.IntlChange,PeerIntl:med(p,'IntlChange'),Complete:complete.length,CompleteMedian:med(complete,'Growth')};
 if(Focus.startsWith('Northeastern')){
  audit.push(summary);
  if(Base===2020&&Band===20) {assert.equal(p.length,31);assert.equal(Faster,1);assert.equal(a.Shift,1.9);assert.equal(med(p,'Growth').toFixed(2),'4.79')}
 }
 for(const r of m){
  add({...common,...r,View:'Comparison', CAGR:100*((r.EndSize/r.StartSize)**(1/(2026-Base))-1),
   Direction:(r.Growth>0?'Growth':r.Growth<0?'Decline':'Flat')+' / '+(r.Shift>0?'ratio up':r.Shift<0?'ratio down':'ratio flat')});
 }
 for(let Edition=Base;Edition<=2026;Edition++){
  const z=ts.filter(x=>x.Edition===Edition),t=z.find(x=>x.Grouping==='Selected'),q=z.filter(x=>x.Grouping==='Peer');
  assert(t&&q.length);
  add({...t,View:'Trend',CountPeers:q.length});
  const b={...key,Edition,Grouping:'Peer median',View:'Trend',CountPeers:q.length};
  for(const k of ['Growth','Shift','IntlChange','Students','Ratio','Intl']) b[k]=med(q,k);
  add(b);
 }
 const change=(a.EndSize*a.EndIntl-a.StartSize*a.StartIntl)/100;
 for(const [School,IntlAdded] of [['International',change],['Other students',a.EndSize-a.StartSize-change]])add({...common,School,IntlAdded,View:'Mix'});
 for(const r of [a,Object.fromEntries(['Growth','Shift','IntlChange'].map(f=>[f,med(p,f)]))])
  add({...common,Grouping:r.Grouping||'Peer median',View:'Summary',Growth:r.Growth,Shift:r.Shift,IntlChange:r.IntlChange});
}
console.table(audit.map(x=>[x.Base,x.Band,x.CountPeers,x.Growth.toFixed(2),x.PeerGrowth.toFixed(2),x.Shift,x.PeerShift,x.Faster,x.Complete,x.CompleteMedian.toFixed(2)]));
assert.equal(audit.length,12);
fs.writeFileSync('campus.csv',output.join('\n')+'\n');
fs.writeFileSync('sensitivity.csv',[Object.keys(audit[0]).join(','),...audit.map(r=>Object.values(r).map(quote).join(','))].join('\n')+'\n');
assert.equal(all("SELECT DISTINCT Focus,Base,Band FROM matched").length,72);
