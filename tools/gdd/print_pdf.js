// Prints the HTML build of the GDD to an A4 PDF with Playwright's Chromium.
const path = require('path');
const { chromium } = require('playwright');

(async () => {
  const [input, output] = process.argv.slice(2);
  const browser = await chromium.launch();
  const page = await browser.newPage();
  await page.goto('file://' + path.resolve(input), { waitUntil: 'load' });
  await page.pdf({
    path: output,
    format: 'A4',
    printBackground: true,
    displayHeaderFooter: true,
    headerTemplate: '<div style="width:100%;font-size:7pt;color:#7a8794;padding:0 16mm;font-family:Inter,sans-serif;text-align:right;">CODE//BREAK · GDD v1.0</div>',
    footerTemplate: '<div style="width:100%;font-size:7pt;color:#7a8794;padding:0 16mm;font-family:Inter,sans-serif;display:flex;justify-content:space-between;"><span>Projeto de Jogos Digitais · UFAPE</span><span><span class="pageNumber"></span> / <span class="totalPages"></span></span></div>',
    preferCSSPageSize: true,
  });
  await browser.close();
})();
