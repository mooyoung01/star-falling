package com.starfalling.server.controller;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class TestController {

    @GetMapping("/api/hello")
    public String hello() {
        return "별똥별 서버가 정상적으로 작동 중입니다! 🌠";
    }
}