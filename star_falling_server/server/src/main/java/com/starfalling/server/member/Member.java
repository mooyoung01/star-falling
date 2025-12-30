package com.starfalling.server.member;

import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Getter
@Table(name = "member")
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class Member {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true)
    private String email;

    @Column(nullable = false)
    private String password;

    @Column(nullable = false, length = 20)
    private String nickname;

    private String profileMessage;

    private String profileImageUrl; // 프로필 사진 경로 추가

    @Builder.Default
    @OneToMany(mappedBy = "member", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<MemberKeyword> keywords = new ArrayList<>(); // 키워드 연관관계 추가

    @Builder.Default
    private Long point = 0L;

    private LocalDateTime createdAt;

    @PrePersist
    public void prePersist() {
        this.createdAt = LocalDateTime.now();
    }

    // --- 비즈니스 로직 ---

    public void addPoint(Long amount) {
        if (this.point == null) this.point = 0L;
        this.point += amount;
    }

    // 프로필 정보 업데이트 (닉네임, 소개글, 이미지)
    public void updateProfile(String nickname, String profileMessage, String profileImageUrl) {
        this.nickname = nickname;
        this.profileMessage = profileMessage;
        if (profileImageUrl != null) {
            this.profileImageUrl = profileImageUrl;
        }
    }

    // 키워드 업데이트 (기존 삭제 후 새로 등록)
    public void updateKeywords(List<String> newKeywords) {
        this.keywords.clear();
        if (newKeywords != null) {
            for (String kw : newKeywords) {
                this.keywords.add(MemberKeyword.builder()
                        .keyword(kw)
                        .member(this)
                        .build());
            }
        }
    }
}