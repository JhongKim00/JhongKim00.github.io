# 개인 연구자 홈페이지

연구실적은 모두 [`_data/publications.yml`](_data/publications.yml) 한 파일에 있고, 홈페이지와 엑셀/CSV가 이 파일을 읽습니다.

## 새 실적 추가

1. `_data/publications.yml`에서 해당 유형 구역의 **맨 위**에 한 건을 붙여 넣습니다.

   ```yaml
   - type: IJ            # IJ / DJ / IC / DC / PT(특허)
     authors: ["J. Kim", "J. Joung"]
     title: "논문 제목"
     venue: "IEEE Trans. Veh. Technol."
     volume: "76"
     number: "1"
     pages: "1-10"
     date: "2027-01"
     url: "https://doi.org/..."
   ```

2. 저장하고 커밋·푸시합니다(GitHub 웹에서 파일을 바로 편집해도 됩니다). 1~2분 뒤 홈페이지에 반영됩니다.

번호, 건수, 정렬, 본인 이름 굵게 표시는 자동입니다. `J. Kim`이 두 명이면 `me: 4`처럼 본인 순서를 적습니다. 학회의 `location`, 수상 `award`, 특허 항목은 데이터 파일 맨 위 설명을 참고하세요.

## 명령 (이 폴더에서)

| 할 일 | 명령 |
|---|---|
| 형식 점검과 건수 확인 | `ruby scripts/export.rb --check` |
| 엑셀/CSV 만들기 (`exports/`) | `ruby scripts/export.rb` |
| 로컬 미리보기 (http://localhost:4000) | `sh scripts/preview.sh` |

소개, 학력, 연구 분야, 연락처는 `index.html`에서 고칩니다.
