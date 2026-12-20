const {chromium} = require('../.review-tools/node_modules/playwright');
const fs = require('node:fs/promises');
const http = require('node:http');
const path = require('node:path');
const assert = require('node:assert/strict');

async function main() {
  const root = path.resolve(__dirname,'../web_admin');
  const server = http.createServer(async (req,res) => {
    const file = path.resolve(root,'.'+new URL(req.url,'http://local').pathname);
    if (!file.startsWith(root+path.sep)) {res.writeHead(403).end();return;}
    try {
      const data = await fs.readFile(file);
      const type = {'.html':'text/html','.js':'text/javascript','.css':'text/css','.png':'image/png'}[path.extname(file)] || 'application/octet-stream';
      res.writeHead(200,{'Content-Type':type});res.end(data);
    } catch (_) {res.writeHead(404).end();}
  });
  await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
  const base = `http://127.0.0.1:${server.address().port}`;
  const browser = await chromium.launch({executablePath:'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe',headless:true});
  const errors=[];
  const user={id:1,name:'Review Admin',role:'admin',is_active:true};
  const vessels=[{id:'a',name:'Alpha',imo_number:'1111111',hydrostatic_points_count:2,lbp_m:100,lightship_mt:1000},{id:'b',name:'Beta',imo_number:'2222222',hydrostatic_points_count:0}];
  const survey={id:'SUR-REVIEW',vessel:{...vessels[0],name:'QA ACCEPTANCE VESSEL - TEST ONLY'},port:'Mumbai',survey_date:'2026-12-20T00:00:00.000000Z',status:'submitted',bl_cargo_mt:0,shore_scale_cargo_mt:0,calculation_results:{cargo_mt:0,quarter_mean_draft_m:5,final_displacement_mt:10000},readings:['FP','FS','MP','MS','AP','AS'].map(station=>({station,reading_m:0})),observations:[{station:'FP',suggested_reading_m:0,confidence:76,image_path:'/storage/qa-photo.png',video_path:'/storage/missing-video.mp4',raw_ocr_text:'<b>5.00</b>',source:'gallery',model_version:'test-model',captured_at:'2026-12-20T10:00:00Z',reviews:[{action:'corrected',reviewed_reading_m:0,correction_reason:'QA correction reason',reviewer_id:1,reviewed_at:'2026-12-20T10:01:00Z'}]}]};
  const users=[{id:1,name:'Review Admin',role:'admin',is_active:true,approval_status:'approved'}, {id:2,name:'Test Surveyor',role:'surveyor',is_active:true,approval_status:'pending',base_port:'Mumbai',default_vessel_id:'a',default_vessel:vessels[0]}];
  try {
    for (const width of [1440,768,390]) {
      const context=await browser.newContext({viewport:{width,height:900}});
      await context.addInitScript(({user})=>{
        if (sessionStorage.getItem('review-seeded')) return;
        sessionStorage.setItem('review-seeded','true');
        sessionStorage.setItem('vessel_draft_admin_token','review-test-token');
        sessionStorage.setItem('vessel_draft_admin_user',JSON.stringify(user));
        localStorage.setItem('vessel_draft_api_base_url','https://api.review.test');
      },{user});
      await context.route('https://api.review.test/**',async route=>{
        const url=new URL(route.request().url());
        if (url.pathname.endsWith('/report.pdf')) { await route.fulfill({status:200,contentType:'application/pdf',body:Buffer.from('%PDF-1.4\nreview fixture')}); return; }
        if (url.pathname === '/storage/qa-photo.png') {
          await route.fulfill({status:200,contentType:'image/png',body:Buffer.from('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jwZkAAAAASUVORK5CYII=','base64')}); return;
        }
        if (url.pathname === '/storage/missing-video.mp4') { await route.fulfill({status:404,body:'Missing QA video'}); return; }
        let body={};
        if(url.pathname.endsWith('/auth/me')) body={user};
        else if(url.pathname.endsWith('/admin/summary')) body={vessels:2,active_members:2};
        else if(url.pathname.endsWith('/admin/users')) body={users};
        else if(url.pathname==='/api/v1/vessels') body={data:vessels,last_page:1,total:2};
        else if(url.pathname==='/api/v1/vessels/a') body={vessel:vessels[0],hydrostatic_points:[{draft_m:10,displacement_mt:2000,tpc_mt_per_cm:1,lcf_m:0,mtc_mt_m:1},{draft_m:5,displacement_mt:1000,tpc_mt_per_cm:1,lcf_m:0,mtc_mt_m:1}]};
        else if(url.pathname==='/api/v1/surveys') body={data:[survey],last_page:1,total:1};
        else if(url.pathname.includes('/surveys/')) body={survey};
        await route.fulfill({status:200,contentType:'application/json',body:JSON.stringify(body)});
      });
      const page=await context.newPage();page.on('pageerror',e=>errors.push(`${width}: ${e.message}`));
      async function checkLayout() {
        const dimensions = await page.evaluate(() => ({width: innerWidth, content: document.documentElement.scrollWidth}));
        assert.ok(dimensions.content <= dimensions.width + 1, `${page.url()} overflows: ${JSON.stringify(dimensions)}`);
      }
      await page.goto(base+'/login.html');
      assert.equal(await page.locator('#serverUrl').inputValue(),'https://api.review.test');
      await page.locator('summary').click();
      await page.locator('#serverUrl').fill('javascript:invalid');
      await page.locator('#forget-password').click();
      await page.locator('#resetIdentifier').fill('qa@example.test');
      await page.locator('#resetButton').click();
      assert.equal(await page.locator('#resetButton').isDisabled(), false);
      assert.equal(await page.locator('#resetButton').getAttribute('aria-busy'), null);
      assert.ok((await page.locator('#resetMessage').innerText()).length > 0);
      await page.locator('#cancelReset').click();

      await page.goto(base+'/fleet.html');
      await page.locator('#vesselsBody tr[data-status]').first().waitFor();
      await page.getByRole('button',{name:/Configured/}).first().click();
      await page.locator('#shipSearch').fill('Beta');
      assert.match(await page.locator('#fleetResultCount').innerText(),/No vessels match/);
      await page.locator('#shipSearch').fill('Alpha');
      assert.match(await page.locator('#fleetResultCount').innerText(),/1 matching/);
      await checkLayout();
      await page.locator('[data-vessel-action=delete]').first().click();
      await page.locator('dialog[open]').waitFor();await page.keyboard.press('Escape');
      assert.equal(await page.locator('dialog[open]').count(),0);
      await page.goto(base+'/surveyors.html');
      await page.locator('#roleFilter').waitFor();await page.locator('#roleFilter').selectOption('surveyor');
      assert.match(await page.locator('#memberResultCount').innerText(),/1 matching/);
      await checkLayout();
      await page.goto(base+'/stability.html');
      await page.waitForFunction(()=>document.querySelectorAll('#hydroBody tr').length===2);
      assert.match(await page.locator('#hydroBody tr').first().innerText(),/5.00 m/);
      await page.locator('#testDraftInput').fill('5');await page.locator('#testDraftInput').dispatchEvent('input');
      await page.evaluate(()=>calculateTestDisp());
      assert.match(await page.locator('#testResultDisp').innerText(),/1,000 MT/);
      await checkLayout();
      await page.goto(base+'/surveys.html');
      await page.waitForFunction(()=>document.querySelector('#markFP').textContent.includes('0'));
      assert.equal(await page.locator('#markFP').innerText(),'0 m');
      const evidence = page.locator('#evidenceGallery .evidence-card').first();
      assert.match(await evidence.innerText(), /OCR suggestion: 0/);
      assert.match(await evidence.innerText(), /Final reading: 0/);
      assert.match(await evidence.innerText(), /QA correction reason/);
      assert.match(await evidence.innerText(), /Raw OCR: <b>5.00<\/b>/);
      assert.equal(await evidence.locator('b').count(),0);
      assert.equal(await evidence.locator('img').getAttribute('src'),'https://api.review.test/storage/qa-photo.png');
      await page.waitForFunction(() => document.querySelector('#evidenceGallery img')?.naturalWidth > 0);
      await evidence.locator('.media-error').waitFor();
      assert.equal(await evidence.locator('a').first().getAttribute('rel'),'noopener');
      await checkLayout();
      const downloadPromise = page.waitForEvent('download');
      await page.locator('#printReportButton').click();
      assert.equal((await downloadPromise).suggestedFilename(), 'survey-SUR-REVIEW.pdf');
      await page.locator('#editSurveyButton').click();
      await page.locator('dialog[open] input').first().fill('-1');
      await page.locator('dialog[open] button[type=submit]').click();
      assert.match(await page.locator('#adminDialogError').innerText(),/finite quantities/);
      await page.keyboard.press('Escape');
      // Escape must not abandon a write that the server may still commit.
      await page.evaluate(() => { void AdminUI.form('Pending write', [{name:'amount',label:'Amount',type:'number',value:1}], () => new Promise(resolve => { window.finishPendingWrite = resolve; })); });
      await page.locator('dialog[open] button[type=submit]').click();
      await page.locator('dialog[aria-busy=true]').waitFor();
      await page.locator('dialog button.is-api-busy').waitFor();
      assert.equal(await page.locator('dialog button[type=submit]').isDisabled(),true);
      await page.keyboard.press('Escape');
      assert.equal(await page.locator('dialog[open]').count(),1);
      await page.evaluate(() => window.finishPendingWrite());
      await page.locator('dialog').waitFor({state:'detached'});
      await page.goto(base+'/index.html');
      await page.locator('#surveysBody tr a').first().waitFor();
      assert.equal(await page.locator('#surveysBody tr').first().locator('td').count(),7);
      await checkLayout();
      if(width===390) await page.screenshot({path:path.resolve(__dirname,'../.review-tools/mobile-admin.png'),fullPage:true});
      if (width === 1440) {
        await page.route('https://api.review.test/api/v1/slow-check', async route => {
          await new Promise(resolve => setTimeout(resolve, 1500));
          await route.fulfill({status:200,contentType:'application/json',body:'{}'}).catch(() => {});
        });
        const timeoutMessage = await page.evaluate(async () => {
          window.VESSEL_ADMIN_REQUEST_TIMEOUT_MS = 1000;
          try { await VesselSurveyAuth.request('/api/v1/slow-check'); return 'unexpected success'; }
          catch (error) { return error.message; }
        });
        assert.match(timeoutMessage, /timed out.*Refresh records/);
        assert.equal(await page.evaluate(() => VesselSurveyAuth.token()),'review-test-token');
      }
      // A suspended/background tab must expire before fresh input resets activity.
      await page.evaluate(() => {
        sessionStorage.setItem('vessel_draft_last_activity', String(Date.now()-31*60000));
        document.dispatchEvent(new Event('pointerdown'));
      });
      await page.waitForURL('**/login.html');
      assert.equal(await page.evaluate(() => sessionStorage.getItem('vessel_draft_admin_token')),null);
      console.log(`Browser checks passed at ${width}px: saved API, combined filters, dialogs, roles, interpolation, zero readings, financial validation, pending-write Escape, idle expiry, dashboard.`);
      await context.close();
    }
    assert.deepEqual(errors,[]);
  } finally {await browser.close();await new Promise(resolve=>server.close(resolve));}
}
main().catch(error=>{console.error(error);process.exitCode=1;});
