// Exécuter avec @electric-sql/pglite, en mémoire, sans accès à Supabase.
import {PGlite} from '@electric-sql/pglite'
import {readFileSync} from 'node:fs'
import assert from 'node:assert/strict'
const db = new PGlite()
await db.exec(`
 create role anon;
 create role authenticated;
 create schema auth;
 create table auth.users(id uuid primary key);
 create table auth.sessions(id uuid primary key, user_id uuid references auth.users on delete cascade);
 create function auth.uid() returns uuid language sql as $$select current_setting('test.uid')::uuid$$;
 create function auth.jwt() returns jsonb language sql as $$select current_setting('test.claims')::jsonb$$;
 insert into auth.users values ('11111111-1111-1111-1111-111111111111'),('22222222-2222-2222-2222-222222222222');
 insert into auth.sessions select id,id from auth.users;`)
await db.exec(readFileSync(new URL('../comptes/installation.sql',import.meta.url),'utf8'))
const login = async (n,age=0)=>{
 const id='00000000-0000-0000-0000-000000000000'.replaceAll('0',String(n))
 await db.query("select set_config('test.uid',$1,false),set_config('test.claims',$2,false)",[id,JSON.stringify({session_id:id,amr:[{method:'otp',timestamp:Math.floor(Date.now()/1000)-age}]})])
}
const sql=async q=>(await db.query('select public.'+q+' as r')).rows[0].r
await db.exec('set role anon')
await assert.rejects(sql('partie_miravva()'))
await db.exec('set role authenticated')
await login(1)
await assert.rejects(db.query('select * from public.parties_godot'))
assert.equal((await sql('partie_miravva()')).revision,0)
assert.equal((await sql("partie_miravva(0,'{}')")).revision,1)
assert.ok((await sql("partie_miravva(0,'{}')")).conflit)
assert.equal((await sql("partie_miravva(1,'{}')")).revision,2)
assert.ok((await sql("partie_miravva(1,'{}')")).conflit)
await login(2)
assert.equal((await sql('partie_miravva()')).revision,0)
await login(1,600)
await assert.rejects(sql("effacer_miravva('SUPPRIMER')"))
await login(1)
await assert.rejects(sql("effacer_miravva('non')"))
assert.ok((await sql("effacer_miravva('SUPPRIMER')")).supprime)
await assert.rejects(sql('partie_miravva()'))
await db.exec('reset role')
assert.equal((await db.query("select * from public.parties_godot")).rows.length,0)
assert.equal((await db.query("select * from auth.users")).rows.length,1)
await db.close()
console.log('OK droits, isolation, versions, suppression contrôlée et session révoquée')
