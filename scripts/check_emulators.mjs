// Run only against local Firebase emulators with the demo-mon project.
import assert from 'node:assert/strict'
import { randomUUID } from 'node:crypto'

const project = 'demo-mon'
const auth = 'http://127.0.0.1:9099'
const root = 'projects/' + project + '/databases/(default)/documents'
const db = 'http://127.0.0.1:8080/v1/' + root
const id = randomUUID().slice(0, 8)
const username = 'an_' + id
let passed = 0

async function request(url, body, token, expected = 200) {
  const headers = { 'Content-Type': 'application/json' }
  if (token) headers.Authorization = 'Bearer ' + token
  const result = await fetch(url, {
    method: body ? 'POST' : 'GET', headers,
    body: body ? JSON.stringify(body) : undefined
  })
  const data = await result.json()
  assert.equal(result.status, expected, url + ' ' + (data.error?.message ?? result.status))
  passed++
  return data
}

function account(action, body) {
  return request(auth + '/identitytoolkit.googleapis.com/v1/accounts:' + action + '?key=demo-mon-local', body)
}

async function mailCode(email, requestType, idToken) {
  await account('sendOobCode', {requestType, ...(idToken ? {idToken} : {email})})
  const {oobCodes} = await request(auth + '/emulator/v1/projects/' + project + '/oobCodes')
  const code = oobCodes.find(c => c.email === email && c.requestType === requestType)
  assert.ok(code?.oobCode)
  return code.oobCode
}

async function signUp(label) {
  const email = label + id + '@example.test'
  const credentials = { email, password: randomUUID(), returnSecureToken: true }
  const initial = await account('signUp', credentials)
  await request(db + '/usernames/' + username, null, initial.idToken, 403)
  await request(db + ':commit', {writes: pair(initial.localId, username)}, initial.idToken, 403)
  const oobCode = await mailCode(email, 'VERIFY_EMAIL', initial.idToken)
  await account('update', {oobCode})
  return account('signInWithPassword', credentials)
}

function pair(uid, handle) {
  return [
    {update: {name: root + '/profiles/' + uid, fields: {
      name: {stringValue:'An'}, username:{stringValue:handle}, avatar:{integerValue:'2'}
    }}},
    {update: {name: root + '/usernames/' + handle, fields: {uid:{stringValue:uid}}}},
  ]
}

const a = await signUp('a')
const b = await signUp('b')
const writes = pair(a.localId, username)
const commit = (items, token, status) => request(db + ':commit', {writes:items}, token, status)
await request(db + '/usernames/' + username, null, null, 403)
await request(db + '/profiles/' + a.localId, null, a.idToken, 404)
await commit([writes[0]], a.idToken, 403)
await commit([writes[1]], a.idToken, 403)
await commit(pair(a.localId, 'Bad_Name'), a.idToken, 403)
await commit(writes, b.idToken, 403)
await commit(writes, a.idToken, 200)
await commit(pair(b.localId, username), b.idToken, 403)
await commit(pair(a.localId, 'second_' + id), a.idToken, 403)
await request(db + '/profiles/' + a.localId, null, b.idToken, 403)
await request(db + '/profiles/' + a.localId, null, a.idToken)
await request(db + '/usernames', null, b.idToken, 403)
await request(db + '/usernames/' + username, null, b.idToken)
await commit(pair(b.localId, 'other_' + id), b.idToken, 200)
// Module 03: profile edits, handle ownership and deletion requests.
const updated = pair(a.localId, username)[0]
updated.update.fields.name.stringValue = 'An Nguyễn'
updated.update.fields.avatar.integerValue = '4'
updated.update.fields.photo = {stringValue:'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/aXcAAAAASUVORK5CYII='}
await commit([updated], b.idToken, 403)
await commit([updated], a.idToken, 200)
const edited = await request(db + '/profiles/' + a.localId, null, a.idToken)
assert.equal(edited.fields.name.stringValue, 'An Nguyễn')
updated.update.fields.avatar.integerValue = '5'
await commit([updated], a.idToken, 403)
updated.update.fields.avatar.integerValue = '2'
updated.update.fields.photo.stringValue = 'broken'
await commit([updated], a.idToken, 403)
updated.update.fields.photo.stringValue = 'iVBORw0KGgo' + 'A'.repeat(150000)
await commit([updated], a.idToken, 403)
const release = {delete: root + '/usernames/' + username}
const nextName = 'new_' + id
const next = pair(a.localId, nextName)
await commit([release], a.idToken, 403)
await commit([release], b.idToken, 403)
await commit([next[0], release], a.idToken, 403)
await commit([...pair(a.localId, 'other_' + id), release], a.idToken, 403)
await commit([...next, release], a.idToken, 200)
await request(db + '/usernames/' + username, null, a.idToken, 404)
const claim = await request(db + '/usernames/' + nextName, null, b.idToken)
assert.equal(claim.fields.uid.stringValue, a.localId)
await commit([...pair(b.localId, username), {delete:root+'/usernames/other_'+id}], b.idToken, 200)
const path = '/accountDeletionRequests/' + a.localId
const deletion = {
  update:{name:root + path, fields:{status:{stringValue:'pending'}}},
  updateTransforms:[{fieldPath:'requestedAt', setToServerValue:'REQUEST_TIME'}]
}
await commit([deletion], b.idToken, 403)
await commit([{update:deletion.update}], a.idToken, 403)
await commit([deletion], a.idToken, 200)
await request(db + path, null, b.idToken, 403)
await request(db + path, null, a.idToken)
await request(db + '/accountDeletionRequests', null, a.idToken, 403)
await commit([deletion], a.idToken, 403)
await commit([{delete:root+path}], b.idToken, 403)
await commit([{delete:root+path}], a.idToken, 200)
await request(db + path, null, a.idToken, 404)
await commit([{delete:root+'/profiles/'+a.localId}], a.idToken, 403)
const changedPassword = randomUUID()
await account('update', {idToken:b.idToken, password:changedPassword, returnSecureToken:true})
await account('signInWithPassword', {email:b.email, password:changedPassword, returnSecureToken:true})
const password = randomUUID()
const oobCode = await mailCode(a.email, 'PASSWORD_RESET')
await account('resetPassword', {oobCode, newPassword:password})
await account('signInWithPassword', {email:a.email, password, returnSecureToken:true})
console.log('OK — ' + passed + ' Auth and Firestore emulator responses checked')
