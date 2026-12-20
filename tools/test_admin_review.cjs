const assert = require('node:assert/strict');
const {test} = require('node:test');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const utils = require('../web_admin/js/admin-utils.js');

test('CSV protects every kind of field and preserves CSV quoting', () => {
  for (const value of ['=HYPERLINK("x")','+cmd','-2+3','@SUM(1)', '\t=1', '\r\n  +1', '\u0000@cmd']) {
    assert.ok(utils.csvCell(value).startsWith('"\''), JSON.stringify(value));
  }
  assert.equal(utils.csvCell('Vessel, "A"\nPort'), '"Vessel, ""A""\nPort"');
  assert.equal(utils.csvCell(0), '"0"');
  assert.equal(utils.csvCell(null), '""');
});
test('Reconciliation preserves positive, negative, zero and missing figures', () => {
  assert.equal(utils.difference(105,100), 5);
  assert.equal(utils.difference(95,100), -5);
  assert.equal(utils.difference(0,0), 0);
  assert.equal(utils.difference(null,100), null);
  assert.equal(utils.difference('',100), null);
  assert.equal(utils.difference('invalid',100), null);
});
test('API settings accept only HTTP(S) origins', () => {
  assert.equal(utils.apiOrigin(' https://api.example.test/ '), 'https://api.example.test');
  for (const input of ['javascript:alert(1)', 'file:///tmp/x', 'https://user:pass@api.test', 'https://api.test/path', 'https://api.test/?x=1']) {
    assert.throws(() => utils.apiOrigin(input));
  }
});
test('Media resolves storage paths against the API and enforces approved origins', () => {
  const base = 'https://api.example.test';
  assert.equal(utils.mediaUrl('/storage/a b.jpg',base),base+'/storage/a%20b.jpg');
  assert.equal(utils.mediaUrl(base+'/storage/a.jpg',base),base+'/storage/a.jpg');
  for (const value of ['javascript:alert(1)', '//evil.test/a.jpg', 'https://evil.test/a.jpg', '/other/a.jpg', 'https://user:pass@api.example.test/a']) {
    assert.equal(utils.mediaUrl(value,base), '');
  }
  assert.equal(utils.mediaUrl('https://cdn.example.test/a.jpg',base,['https://cdn.example.test']), 'https://cdn.example.test/a.jpg');
});
test('All operational pages and shared scripts parse as JavaScript', () => {
  for (const file of ['index','login','fleet','surveyors','surveys','stability']) {
    const html = fs.readFileSync(path.join(__dirname,`../web_admin/${file}.html`),'utf8');
    let index = 0;
    for (const script of html.matchAll(/<script\b[^>]*>([\s\S]*?)<\/script>/gi)) {
      new vm.Script(script[1], {filename:`${file}.html:inline-${index++}`});
    }
  }
  for (const file of ['auth','admin-data','admin-shell','admin-ui','admin-utils']) {
    new vm.Script(fs.readFileSync(path.join(__dirname,`../web_admin/js/${file}.js`),'utf8'), {filename:file+'.js'});
  }
});
