package com.starfalling.server.member;

import com.starfalling.server.member.dto.SignupRequest;
import com.starfalling.server.member.dto.LoginRequest;
import com.starfalling.server.member.dto.ProfileUpdateDto;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.HashMap;
import java.util.Map;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/members")
public class MemberController {

    private final MemberService memberService;

    @PostMapping("/signup")
    public ResponseEntity<Map<String, String>> signup(@RequestBody SignupRequest request) {
        try {
            Member member = Member.builder()
                    .email(request.getEmail())
                    .password(request.getPassword())
                    .nickname(request.getNickname())
                    .build();
            memberService.join(member);
            Map<String, String> response = new HashMap<>();
            response.put("message", "회원가입이 완료되었습니다!");
            return ResponseEntity.ok(response);
        } catch (IllegalStateException e) {
            Map<String, String> error = new HashMap<>();
            error.put("message", e.getMessage());
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(error);
        }
    }

    @PostMapping("/login")
    public ResponseEntity<Map<String, String>> login(@RequestBody LoginRequest request) {
        try {
            Member member = memberService.login(request.getEmail(), request.getPassword());
            Map<String, String> response = new HashMap<>();
            response.put("message", "로그인 성공!");
            response.put("nickname", member.getNickname());
            response.put("email", member.getEmail());
            return ResponseEntity.ok(response);
        } catch (IllegalStateException e) {
            Map<String, String> error = new HashMap<>();
            error.put("message", e.getMessage());
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(error);
        }
    }

    // 프로필 수정 API 추가
    @PostMapping("/profile")
    public ResponseEntity<Map<String, String>> updateProfile(
            @RequestPart("data") ProfileUpdateDto request,
            @RequestPart(value = "image", required = false) MultipartFile image
    ) {
        try {
            // 이미지 저장 로직 예시 (실제 구현 시 FileService 등을 통해 파일 저장)
            String imageUrl = null;
            if (image != null && !image.isEmpty()) {
                // 저장 후 해당 이미지의 URL이나 파일명을 리턴받아 사용
                imageUrl = "profile_" + image.getOriginalFilename();
            }

            // 현재는 테스트용으로 ID 1번 유저를 수정한다고 가정
            memberService.updateProfile(1L, request, imageUrl);

            Map<String, String> response = new HashMap<>();
            response.put("message", "프로필 수정 완료");
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            Map<String, String> error = new HashMap<>();
            error.put("message", "수정 실패: " + e.getMessage());
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(error);
        }
    }
}