package com.spring.springGroupS08.vo;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

import javax.validation.constraints.Email;
import javax.validation.constraints.NotBlank;
import javax.validation.constraints.Past;
import javax.validation.constraints.Pattern;
import javax.validation.constraints.Size;

import org.springframework.format.annotation.DateTimeFormat;

import lombok.Data;

@Data
public class UserVO {
	private int idx;                 // 유저 고유 ID
	
	@NotBlank(message = "아이디를 입력해주세요.")
	@Size(min = 4, max = 20, message = "아이디는 4~20글자 이내여야합니다.")
	@Pattern(regexp = "^[a-zA-Z0-9_]{4,20}$", message = "아이디는 영문과 숫자만 입력해주세요.")
  private String mid;              // 로그인 ID
	@NotBlank(message = "비밀번호를 입력해주세요.")
	@Pattern(regexp = "^(?=.*[a-zA-Z])(?=.*\\d|.*[^\\w\\s]).{8,16}",
					 message = "비밀번호는 8~16자, 영문/숫자/특수문자 중 2가지 이상을 포함해야합니다."
			)
	@Size(min = 8, max = 16, message = "비밀번호는 8~16자리 이내로 입력해주세요.")
  private String password;         // 비밀번호 (암호화 저장)
	@NotBlank(message = "이메일을 입력해주세요.")
	@Email(message = "이메일 형식이 올바르지 않습니다.")
  private String email;            // 이메일
	@NotBlank(message = "성명을 입력해주세요.")
	@Pattern(regexp = "[가-힣]{2,3}$", message = "성명은 한글로 입력해주세요.")
  private String name;             // 이름
	@NotBlank(message = "닉네임을 입력해주세요.")
  private String nickname;         // 닉네임
  @DateTimeFormat(pattern = "yyyy-MM-dd")
  @Past(message = "생년월일을 확인해주세요.")
  private LocalDate birthDate;     // 생년월일
  private String gender;           // 성별 (M,F,O)
  @Size(min = 10, max = 15, message = "전화번호는 10~15글자 이내여야합니다.")
  @Pattern(regexp = "^[0-9-]{10,15}$", message = "전화번호 형식이 올바르지 않습니다.")
  private String phoneNumber;      // 전화번호
  @NotBlank(message = "주소를 입력해주세요.")
  private String address;          // 주소 (우편번호, 주소, 상세주소 포함)
  private LocalDateTime regDate;   // 가입일
  private LocalDateTime modDate;   // 수정일
  private Integer status;          // 상태 (1=활성, 0=비활성)
  private String profileImage;		 // 프로필 이미지
  private String provider;				 // 소셜 로그인
  
  // 확장팩
  private List<String> roles;
}
