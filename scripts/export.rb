#!/usr/bin/env ruby
# _data/publications.yml → exports/publications.csv, exports/publications.xlsx
# 사용: ruby scripts/export.rb        (macOS 기본 Ruby만 있으면 된다)
#       ruby scripts/export.rb --check (형식 점검과 건수만 출력)
Encoding.default_external = Encoding.default_internal = "UTF-8"
require "yaml"; require "csv"; require "date"; require "tmpdir"; require "fileutils"

ROOT  = File.expand_path("..", __dir__)
NAMES = { "IJ"=>"국제학술지", "DJ"=>"국내학술지", "IC"=>"국제학회", "DC"=>"국내학회", "PT"=>"특허" }
FIELDS = %w[type authors me title venue volume number pages location date url award application_no registration_no registration_date doi pdf code]
load_yaml = ->(f) { s = File.read(File.join(ROOT, f)); YAML.respond_to?(:unsafe_load) ? YAML.unsafe_load(s) : YAML.load(s) }
SELF_NAME = load_yaml.("_config.yml")["author_short"]
pubs = load_yaml.("_data/publications.yml")

# ---- 점검 ----
errors = []
pubs.each_with_index do |p, i|
  tag = "#{i + 1}번째 항목(#{p["title"].to_s[0, 30]})"
  errors << "#{tag}: type은 #{NAMES.keys.join("/")} 중 하나여야 함" unless NAMES[p["type"]]
  errors << "#{tag}: title 없음" if p["title"].to_s.strip.empty?
  patent = p["type"] == "PT"
  valid = begin
    d = p["date"].to_s
    d =~ (patent ? /\A\d{4}-\d\d-\d\d\z/ : /\A\d{4}-\d\d(-\d\d)?\z/) && Date.iso8601(d.size == 7 ? d + "-01" : d)
  rescue ArgumentError
    false
  end
  errors << "#{tag}: date 형식은 #{patent ? '"2026-07-15"' : '"2026-07"'}" unless valid
  unknown = p.keys - FIELDS
  errors << "#{tag}: 모르는 항목 #{unknown.join(", ")}" unless unknown.empty?
  errors << "#{tag}: doi는 https://doi.org/ 없이 \"10.xxxx/...\" 형식" if p["doi"] && p["doi"].to_s !~ %r{\A10\.\d{4,}/\S+\z}
  %w[url pdf code].each { |k| errors << "#{tag}: #{k}는 http로 시작하는 주소여야 함" if p[k] && p[k].to_s !~ %r{\Ahttps?://\S+\z} }
  if patent
    errors << "#{tag}: application_no 없음" unless p["application_no"]
  else
    a = p["authors"]
    if !a.is_a?(Array) then errors << "#{tag}: authors는 [\"J. Kim\", ...] 형식"
    else
      errors << "#{tag}: 저자에 #{SELF_NAME} 없음" unless a.include?(SELF_NAME)
      errors << "#{tag}: #{SELF_NAME}이 두 명 이상이니 me(본인 순서)를 적어야 함" if a.count(SELF_NAME) > 1 && !p["me"]
      errors << "#{tag}: me: #{p["me"]} 위치가 #{SELF_NAME}이 아님" if p["me"] && (!p["me"].is_a?(Integer) || p["me"] < 1 || a[p["me"] - 1] != SELF_NAME)
    end
    errors << "#{tag}: venue 없음" unless p["venue"]
  end
end
pubs.select { |p| p["doi"] }.group_by { |p| p["doi"].downcase }.each { |k, v| errors << "같은 doi가 #{v.size}건: #{k}" if v.size > 1 }
pubs.group_by { |p| [p["type"], p["title"]] }.each { |k, v| errors << "중복: #{k.join(" ")}" if v.size > 1 }
abort("데이터 오류 #{errors.size}건\n- " + errors.join("\n- ")) unless errors.empty?

# ---- 정렬·번호 (홈페이지 _includes/sorted.html 과 같은 규칙) ----
HEAD = %w[번호 구분 제목 저자 저자수 본인순서 제1저자 학술지/학술대회 권 호 시작페이지 끝페이지 개최지 연도 월 게재/발표/출원일 링크 수상 출원번호 등록번호 등록일 DOI PDF 코드]
rows = NAMES.keys.flat_map do |t|
  list = pubs.each_with_index.select { |p, _| p["type"] == t }
             .sort_by { |p, i| d = p["date"].to_s; [d.size == 7 ? d + "-00" : d, -i] }.reverse
  list.each_with_index.map do |(p, _), n|
    a = p["authors"] || []; me = p["me"] || (a.index(SELF_NAME) || -1) + 1
    from, to = p["pages"].to_s.split(/[-–]/); d = p["date"].to_s
    ["#{t}#{list.size - n}", NAMES[t], p["title"], a.join(", "), a.empty? ? nil : a.size, a.empty? ? nil : me,
     a.empty? ? nil : (me == 1 ? "Y" : "N"), p["venue"], p["volume"], p["number"], from, to || from, p["location"],
     d[0, 4].to_i, d[5, 2].to_i, d, p["url"], p["award"], p["application_no"], p["registration_no"], p["registration_date"]&.to_s, p["doi"], p["pdf"], p["code"]]
  end
end
NAMES.each { |t, n| puts "#{t} #{n}: #{pubs.count { |p| p["type"] == t }}건" }
puts "합계: #{pubs.size}건"
exit if ARGV.include?("--check")

out = File.join(ROOT, "exports"); FileUtils.mkdir_p(out)
# BOM을 붙여야 Excel에서 한글이 깨지지 않는다
File.write(File.join(out, "publications.csv"), "\uFEFF" + CSV.generate { |c| c << HEAD; rows.each { |r| c << r } })

# ---- XLSX (외부 라이브러리 없이 최소 구성) ----
esc = ->(s) { s.to_s.gsub("&", "&amp;").gsub("<", "&lt;").gsub(">", "&gt;").gsub('"', "&quot;") }
col = ->(i) { i < 26 ? (65 + i).chr : (64 + i / 26).chr + (65 + i % 26).chr }
WIDTH = [8, 11, 60, 42, 8, 9, 8, 42, 7, 7, 11, 10, 20, 7, 6, 17, 40, 24, 18, 14, 13, 30, 30, 30]
WRAP = [2, 3, 7]
sheet = lambda do |data|
  body = ([HEAD] + data).each_with_index.map do |r, y|
    cells = r.each_with_index.map do |v, x|
      next if v.nil? || v == ""
      ref = "#{col.(x)}#{y + 1}"; st = y.zero? ? 1 : (WRAP.include?(x) ? 2 : 3)
      v.is_a?(Integer) ? %(<c r="#{ref}" s="#{st}"><v>#{v}</v></c>) : %(<c r="#{ref}" s="#{st}" t="inlineStr"><is><t xml:space="preserve">#{esc.(v)}</t></is></c>)
    end
    %(<row r="#{y + 1}">#{cells.join}</row>)
  end
  %(<?xml version="1.0" encoding="UTF-8" standalone="yes"?><worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><sheetViews><sheetView workbookViewId="0"><pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/></sheetView></sheetViews><cols>) +
    WIDTH.each_with_index.map { |w, i| %(<col min="#{i + 1}" max="#{i + 1}" width="#{w}" customWidth="1"/>) }.join +
    %(</cols><sheetData>#{body.join}</sheetData><autoFilter ref="A1:#{col.(HEAD.size - 1)}#{data.size + 1}"/></worksheet>)
end
sheets = [["전체", rows]] + NAMES.values.map { |n| [n, rows.select { |r| r[1] == n }] }
xml = %(<?xml version="1.0" encoding="UTF-8" standalone="yes"?>)
rel = "http://schemas.openxmlformats.org/officeDocument/2006/relationships"
pkg = "http://schemas.openxmlformats.org/package/2006"
ct  = "application/vnd.openxmlformats-officedocument.spreadsheetml"
main = %(xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main")
files = {
  "[Content_Types].xml" => %(#{xml}<Types xmlns="#{pkg}/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/workbook.xml" ContentType="#{ct}.sheet.main+xml"/><Override PartName="/xl/styles.xml" ContentType="#{ct}.styles+xml"/>#{sheets.each_index.map { |i| %(<Override PartName="/xl/worksheets/sheet#{i + 1}.xml" ContentType="#{ct}.worksheet+xml"/>) }.join}</Types>),
  "_rels/.rels" => %(#{xml}<Relationships xmlns="#{pkg}/relationships"><Relationship Id="rId1" Type="#{rel}/officeDocument" Target="xl/workbook.xml"/></Relationships>),
  "xl/workbook.xml" => %(#{xml}<workbook #{main} xmlns:r="#{rel}"><sheets>#{sheets.each_with_index.map { |(n, _), i| %(<sheet name="#{n}" sheetId="#{i + 1}" r:id="rId#{i + 1}"/>) }.join}</sheets></workbook>),
  "xl/_rels/workbook.xml.rels" => %(#{xml}<Relationships xmlns="#{pkg}/relationships">#{sheets.each_index.map { |i| %(<Relationship Id="rId#{i + 1}" Type="#{rel}/worksheet" Target="worksheets/sheet#{i + 1}.xml"/>) }.join}<Relationship Id="rId99" Type="#{rel}/styles" Target="styles.xml"/></Relationships>),
  "xl/styles.xml" => %(#{xml}<styleSheet #{main}><fonts count="2"><font><sz val="11"/><name val="맑은 고딕"/></font><font><b/><sz val="11"/><name val="맑은 고딕"/></font></fonts><fills count="3"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill><fill><patternFill patternType="solid"><fgColor rgb="FFE8EEF5"/></patternFill></fill></fills><borders count="1"><border/></borders><cellStyleXfs count="1"><xf/></cellStyleXfs><cellXfs count="4"><xf/><xf fontId="1" fillId="2" applyFont="1" applyFill="1"/><xf applyAlignment="1"><alignment vertical="top" wrapText="1"/></xf><xf applyAlignment="1"><alignment vertical="top"/></xf></cellXfs></styleSheet>)
}
sheets.each_with_index { |(_, d), i| files["xl/worksheets/sheet#{i + 1}.xml"] = sheet.(d) }
xlsx = File.join(out, "publications.xlsx")
Dir.mktmpdir do |tmp|
  files.each { |f, s| q = File.join(tmp, f); FileUtils.mkdir_p(File.dirname(q)); File.write(q, s) }
  FileUtils.rm_f(xlsx)
  Dir.chdir(tmp) { system("/usr/bin/zip", "-q", "-X", xlsx, *files.keys) || abort("xlsx 압축 실패") }
end
puts "저장: exports/publications.csv, exports/publications.xlsx"
