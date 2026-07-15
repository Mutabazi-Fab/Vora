package com.vora.Vora_App;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.scheduling.annotation.EnableScheduling;

@SpringBootApplication
@EnableScheduling
public class VoraAppApplication {

	public static void main(String[] args) {
		SpringApplication.run(VoraAppApplication.class, args);
	}

}
