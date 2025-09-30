# mot. - 액티빅티를 예약하고 커뮤니티를 통해 경험을 공유할 수 있는 플랫폼앱


### ⭐️ 스크린샷
<table>
<tr line-height:0>
  <td><img src="https://github.com/user-attachments/assets/8c4f5ef8-6193-49d7-8f6a-36f540b56ac3" width="180" height="320"></td>
  <td><img src="https://github.com/user-attachments/assets/eb30b5f0-3c0a-4aaf-8255-610b9e61047b" width="180" height="320"></td>
  <td><img src="https://github.com/user-attachments/assets/7ae6d4b7-89af-4fad-8eca-5464c967822b" width="180" height="320"></td>
  <td><img src="https://github.com/user-attachments/assets/77f4b808-0154-4692-92e1-0dd2f6487d19" width="180" height="320"></td>
</tr>
<tr>
  <td>메인</td>
  <td>액티비티 상세</td>
  <td>커뮤니티</td>
  <td>프로필</td></td>
</tr>
</table>

---

### ✅ 개발환경

- iOS16+
- iOS 2인,  서버 2인, 디자인 1인 
- 2024.07.28 ~ 08.26

---

### 👩🏼‍💻 주요 기술

- UI : ```SwiftUI```
- Database : ```Realm```
- Network: ```Alamofire```, ```SocketIO```
- Architecture: ```MVI```
- Design Pattern: ```DTO```, ```Router```, ```Repository```
- etc: ```Swift Concurrency```, ```FCM```

---

### 📚 주요 기능

- 액티빅티 조회 및 예약
- 액티빅티 제목기반 검색 
- 위치기반 커뮤니티 포스트 조회
- 댓글 및 대댓글 
- 판매자와의 1:1 채팅
- 내 프로필 조회 및 관리
- 리뷰 조회 및 관리
- Push 알림 

---

### 🧐 개발 포인트
- Github Flow를 통한 협업
- 단방향 상태관리를 위한 MVI 활용 
- 외부에서 네비게이션 경로를 변경해주기 위해(푸시알림을 통한 채팅방 이동) 화면 전환을 전역적으로 관리
- Actor를 활용한 리프레시 토큰 갱신
- 로컬DB 내 채팅데이터 로드 시 커서 기반 페이지네이션
- FCM 기반 실시간 푸시 알림 기능 개발
- 메모리/디스크 기반 이미지 캐싱 구현
- iamport를 활용한 액티빅티 결제
- SocketIO를 통한 실시간 채팅 구현
- 키체인을 통한 토큰 관리
- 상태코드 및 네트워크 모니터링을 통해 환경에 따른 에러핸들링 
- WKWebView 브릿지를 활용한 배너 구현

