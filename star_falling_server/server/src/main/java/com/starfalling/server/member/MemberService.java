package com.starfalling.server.member;

import com.starfalling.server.member.dto.ProfileUpdateDto;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class MemberService {

    private final MemberRepository memberRepository;

    @Transactional
    public Long join(Member member) {
        validateDuplicateMember(member);
        memberRepository.save(member);
        return member.getId();
    }

    private void validateDuplicateMember(Member member) {
        memberRepository.findByEmail(member.getEmail())
                .ifPresent(m -> {
                    throw new IllegalStateException("이미 존재하는 회원입니다.");
                });
    }

    public Member login(String email, String password) {
        return memberRepository.findByEmailAndPassword(email, password)
                .orElseThrow(() -> new IllegalStateException("이메일 또는 비밀번호가 맞지 않습니다."));
    }

    // 프로필 수정 기능 추가
    @Transactional
    public void updateProfile(Long memberId, ProfileUpdateDto dto, String imageUrl) {
        Member member = memberRepository.findById(memberId)
                .orElseThrow(() -> new IllegalArgumentException("해당 회원을 찾을 수 없습니다."));

        // 닉네임, 소개, 이미지 주소 변경
        member.updateProfile(dto.getNickname(), dto.getIntroduction(), imageUrl);

        // 키워드 리스트 변경
        member.updateKeywords(dto.getKeywords());
    }
}