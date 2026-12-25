# 개인 연구자 홈페이지

연구실적은 모두 [`_data/publications.yml`](_data/publications.yml) 한 파일에 있고, 홈페이지, CV, 엑셀/CSV가 이 파일을 읽습니다.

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
     doi: "10.1109/TVT.2027.1234567"
     url: "https://ieeexplore.ieee.org/document/..."
     pdf: "https://..."
     code: "https://github.com/..."
   ```

2. 저장하고 커밋·푸시합니다(GitHub 웹에서 파일을 바로 편집해도 됩니다). 1~2분 뒤 홈페이지에, 몇 분 뒤 CV PDF에 반영됩니다.

없는 항목은 줄을 지우면 됩니다. `doi`, `pdf`, `code`는 값이 있을 때만 버튼이 나오고, `url`이 없으면 제목이 DOI로 연결됩니다. BibTeX는 자동으로 만들어집니다. `pdf`에는 공개해도 되는 파일의 주소만 적으세요.

번호, 건수, 정렬, 본인 이름 굵게 표시, 연도 필터는 자동입니다. `J. Kim`이 두 명이면 `me: 4`처럼 본인 순서를 적습니다. 학회의 `location`, 수상 `award`, 특허 항목은 데이터 파일 맨 위 설명을 참고하세요.

## 명령 (이 폴더에서)

| 할 일 | 명령 |
|---|---|
| 형식 점검과 건수 확인 | `ruby scripts/export.rb --check` |
| 엑셀/CSV 만들기 (`exports/`) | `ruby scripts/export.rb` |
| 로컬 미리보기 (http://localhost:4000) | `sh scripts/preview.sh` |

## 소개 정보와 CV

소개, 학력, 연구 분야, 연락처는 [`_data/profile.yml`](_data/profile.yml)에서 고칩니다. 홈과 CV에 함께 반영됩니다.

CV PDF(`assets/Jaehong_Kim_CV.pdf`)는 푸시할 때마다 GitHub Actions가 다시 만들어 저장소에 커밋합니다. 그래서 이 컴퓨터에서 다음 작업을 하기 전에 `git pull`을 먼저 하세요.
