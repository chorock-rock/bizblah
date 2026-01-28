class AppConstants {
  // 게시판 활성화 최소 인원
  static const int minMembersForBoardActivation = 7;

  // 브랜드 매칭 키워드 (사업자명에서 추출)
  static const Map<String, List<String>> brandKeywords = {
    'CU': ['CU', '씨유', '씨유편의점'],
    'GS25': ['GS25', '지에스25', 'GS25편의점'],
    '이디야': ['이디야', '이디야커피', 'EDIYA'],
    '파리바게뜨': ['파리바게뜨', '파리바게트', 'PARIS BAGUETTE'],
    '스타벅스': ['스타벅스', 'STARBUCKS'],
    '투썸플레이스': ['투썸플레이스', '투썸', 'A TWOSOME PLACE'],
    // 추가 브랜드...
  };
}
