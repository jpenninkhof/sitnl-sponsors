sap.ui.define(["sap/ui/thirdparty/jszip"], function (JSZip) {
    "use strict";

    // Minimal .xlsx writer: a title row (bold, large), an empty row, a header row (bold)
    // and the data rows. All cells are text, except the last column, which is a date and
    // time. Text is never read as a formula.
    function esc(text) {
        return String(text == null ? "" : text)
            .replace(/[\u0000-\u0008\u000b\u000c\u000e-\u001f]/g, "")
            .replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
    }

    function letter(n) { // 0 -> A
        var s = "";
        for (n += 1; n > 0; n = Math.floor((n - 1) / 26)) s = String.fromCharCode(65 + ((n - 1) % 26)) + s;
        return s;
    }

    function text(ref, value, style) {
        return '<c r="' + ref + '" t="inlineStr"' + (style ? ' s="' + style + '"' : "") + "><is><t xml:space=\"preserve\">" + esc(value) + "</t></is></c>";
    }

    // Styles: 1 title, 2 header, 3 date and time, 4 wrapped text
    var STYLES = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
        '<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">' +
        '<numFmts count="1"><numFmt numFmtId="164" formatCode="yyyy\\-mm\\-dd\\ hh:mm"/></numFmts>' +
        '<fonts count="3"><font><sz val="11"/><name val="Calibri"/></font>' +
        '<font><b/><sz val="18"/><name val="Calibri"/></font>' +
        '<font><b/><sz val="11"/><name val="Calibri"/></font></fonts>' +
        '<fills count="3"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill>' +
        '<fill><patternFill patternType="solid"><fgColor rgb="FFE8EDF3"/><bgColor indexed="64"/></patternFill></fill></fills>' +
        '<borders count="2"><border><left/><right/><top/><bottom/><diagonal/></border>' +
        '<border><left/><right/><top/><bottom style="thin"><color rgb="FF8896A5"/></bottom><diagonal/></border></borders>' +
        '<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>' +
        '<cellXfs count="5"><xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>' +
        '<xf numFmtId="0" fontId="1" fillId="0" borderId="0" xfId="0" applyFont="1"/>' +
        '<xf numFmtId="0" fontId="2" fillId="2" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1"/>' +
        '<xf numFmtId="164" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>' +
        '<xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0" applyAlignment="1"><alignment vertical="top" wrapText="1"/></xf></cellXfs>' +
        '<cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles>' +
        "</styleSheet>";

    function serial(iso) { // ISO date text -> Excel date number (null if not a date)
        var ms = Date.parse(iso);
        return isNaN(ms) ? null : ms / 86400000 + 25569;
    }

    return {
        /**
         * @param {string} title  event name, shown at the top
         * @param {string[]} head  column headings; the last column holds ISO dates
         * @param {string[][]} rows
         * @returns {Promise<Blob>}
         */
        build: function (title, head, rows) {
            var last = head.length - 1;
            var widths = head.map(function (h) { return Math.max(String(h).length, 10); });
            rows.forEach(function (r) {
                r.forEach(function (v, n) { if (n < last) widths[n] = Math.min(Math.max(widths[n], String(v).length), 60); });
            });
            widths[last] = 18;

            var xml = ['<row r="1" ht="26" customHeight="1">' + text("A1", title, 1) + "</row>"];
            xml.push('<row r="3">' + head.map(function (h, n) { return text(letter(n) + "3", h, 2); }).join("") + "</row>");
            rows.forEach(function (row, i) {
                var r = i + 4;
                xml.push('<row r="' + r + '">' + row.map(function (v, n) {
                    var ref = letter(n) + r;
                    if (n === last && serial(v) !== null) return '<c r="' + ref + '" s="3"><v>' + serial(v) + "</v></c>";
                    return text(ref, v, n < last && String(v).length > widths[n] ? 4 : 0);
                }).join("") + "</row>");
            });

            var sheet = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
                '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">' +
                '<dimension ref="A1:' + letter(last) + (rows.length + 3) + '"/>' +
                '<sheetViews><sheetView workbookViewId="0" tabSelected="1"><pane ySplit="3" topLeftCell="A4" activePane="bottomLeft" state="frozen"/></sheetView></sheetViews>' +
                '<sheetFormatPr defaultRowHeight="15"/>' +
                "<cols>" + widths.map(function (w, n) { return '<col min="' + (n + 1) + '" max="' + (n + 1) + '" width="' + (w + 2) + '" customWidth="1"/>'; }).join("") + "</cols>" +
                "<sheetData>" + xml.join("") + "</sheetData></worksheet>";

            var zip = new JSZip();
            zip.file("[Content_Types].xml", '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/><Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/><Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/></Types>');
            zip.file("_rels/.rels", '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/></Relationships>');
            zip.file("xl/workbook.xml", '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets><sheet name="Participants" sheetId="1" r:id="rId1"/></sheets></workbook>');
            zip.file("xl/_rels/workbook.xml.rels", '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/><Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/></Relationships>');
            zip.file("xl/styles.xml", STYLES);
            zip.file("xl/worksheets/sheet1.xml", sheet);
            var mimeType = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";
            // JSZip 3 is asynchronous, the older version shipped with some UI5 versions is not
            return zip.generateAsync
                ? zip.generateAsync({ type: "blob", mimeType: mimeType, compression: "DEFLATE" })
                : Promise.resolve(zip.generate({ type: "blob", mimeType: mimeType, compression: "DEFLATE" }));
        },

        save: function (blob, filename) {
            var url = URL.createObjectURL(blob);
            var link = document.createElement("a");
            link.href = url;
            link.download = filename;
            document.body.appendChild(link);
            link.click();
            document.body.removeChild(link);
            setTimeout(function () { URL.revokeObjectURL(url); }, 10000);
        }
    };
});
