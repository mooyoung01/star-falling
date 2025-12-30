package com.starfalling.server.member.dto;

import lombok.Getter;
import lombok.Setter;
import java.util.List;

@Getter
@Setter
public class ProfileUpdateDto {
    private String nickname;
    private String introduction; // profileMessage에 저장될 내용
    private List<String> keywords;
}