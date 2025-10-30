package com.spring.springGroupS08.service;

import java.io.File;
import java.io.IOException;
import java.util.List;
import java.util.UUID;

import javax.servlet.http.HttpSession;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import com.spring.springGroupS08.dao.ProductDAO;
import com.spring.springGroupS08.vo.ProductImageVO;
import com.spring.springGroupS08.vo.ProductVO;
import com.spring.springGroupS08.vo.UserVO;

@Service
public class ProductServiceImpl implements ProductService {
	@Autowired ProductDAO productDAO;
	
	/* 상품등록 */
	// 1. 업로드 경로 확보, 2. MultipartFile 저장(UUID + 확장자), 3. vo에 이미지 경로 세팅, 4. DAO 호출(DB insert) 
	@Override
	public int createProduct(ProductVO vo, List<MultipartFile> files, HttpSession session) {
		// 상품 기본 정보 Insert
		vo.setStatus(1);
		int res = productDAO.insertProduct(vo);
		if(res == 0) return 0;
		UserVO loginUser = (UserVO) session.getAttribute("sLoginUser");
		// 업로드 경로
		String realPath = session.getServletContext().getRealPath("/resources/data/product");
		// 만약 해당 경로가 존재하지 않으면 새로 생성한다.
		// - dir.exists() : 해당 경로(폴더/파일)가 존재하는지 확인
		// - mkdirs()			: 폴더가 없을 경우, 중간 경로까지 전부 생성
		File dir = new File(realPath);
		// dir 경로를 확인하고 없으면 중간경로까지 생성
		if(!dir.exists()) dir.mkdirs();
		for(MultipartFile file : files) {
			// 업로드 파일 없으면 default.jpg 저장
			if(file == null ||  file.isEmpty()) {
				ProductImageVO defaultImage = new ProductImageVO();
				defaultImage.setProductId(vo.getProductId());
				defaultImage.setOriginalName("default.jpg");
				defaultImage.setStoredName("default.jpg");
				defaultImage.setSize(0L);
				productDAO.insertProductImages(defaultImage);
				return res;
			}
			// MultipartFile file : 클라이언트에서 업로드 된 파일을 담고 있는 객체
			// getOriginalFilename: 클라이언트에서 업로드한 원본 파일명을 가지고 옴
			String oFileName = file.getOriginalFilename();
			
			// 파일이 null이 아니고 비어있지 않을 때만 처리
			if(oFileName != null && !oFileName.isEmpty()) {
				// 확장자 추출 : .jsp, .png 등 파일명은 바뀌어도 확장자는 동일하게 사용해야 하기 때문
				String sFileName = oFileName.substring(oFileName.lastIndexOf("."));
				// UUID + 확장자 조합으로 새 파일명 생성 → 중복 방지
				// 로그인된 사용자의 idx를 조합하여 누가 올렸는지 추적 / 외부 노출 시 제 3자는 idx의 의미 모름.
				String nFileName = UUID.randomUUID().toString() + "_" + loginUser.getIdx() + sFileName;
				
				// 업로드된 파일을 서버에 저장하는 단계
				// 1. 파일 객체 생성
				// - File 클래스는 실제 디스크(서버)에 존재할 '파일'을 가르키는 객체
				// - 여기서는 realPath(폴더 경로) + nFileName(파일 이름) 합쳐서 경로를 지정
				// - 이 시점에는 파일이 "생성된 것처럼 보이는 객체"일 뿐, 실제로 디스크에 쓰이지는 않음
				File dest = new File(realPath, nFileName);
	
				// 2. 업로드된 파일 데이터를 실제 서버에 저장
				// - transferTo() : MultipartFile 인터페이스에 정의된 메서드
				// - 업로드된 파일의 내용을 위에 지정한 file 객체(dest) 위치에 저장한다.
				// 동작방식 : 
				//	(1) 사용자가 업로드한 파일은 서버의 임시 저장소(temp)에 보관됨
				//	(2) transferTo()를 호출하면 temp에 있는 파일 데이터를 dest 경로로 복사/이동
				//	(3) 복사 후 dest 경로에 실제 파일이 생성됨
				try {
					// MultipartFile 제공해주는 transferTo()메서드로 In/OutputStream을 사용하지 않고 지정한 경로에 파일을 저장
					file.transferTo(dest);
				} catch (IOException | IllegalStateException e) {
					e.printStackTrace();
					return 0;
				} 
			
				ProductImageVO imageVO = new ProductImageVO();
				imageVO.setProductId(vo.getProductId());
				imageVO.setOriginalName(oFileName);
				imageVO.setStoredName(nFileName);
				imageVO.setSize(file.getSize());
				
				productDAO.insertProductImages(imageVO);
			}
		}
		return res;
	}
	@Override
	public List<ProductVO> getAllProduct() {
		return productDAO.getAllProduct();
	}
	/* 상품 품절 */
	@Override
	public int updateStatus(long productId, int status) {
		return productDAO.updateStatus(productId, status);
	}
	/* 상품 삭제 */
	@Transactional
	@Override
	public int deleteProduct(long productId, HttpSession session) {
		// 1. 이미지 목록 불러오기
		//		- 삭제 기능은 서비스 레벨에서 1개의 메서드(deleteProduct)이지만
		// 		- DB가 수행해야 하는 작업은 2개(상품 / 이미지)로 1개의 메서드에서 2개의 DAO 메서드를 호출
		//		* ON DELETE CASCADE: DB의 row행만 지워줌, 실제 파일(data)은 삭제 되지 않음
		List<ProductImageVO> images = productDAO.getProductImages(productId);
		String realPath = session.getServletContext().getRealPath("/resources/data/product");
		// 2. 서버에 있는 실제 파일 삭제 (default.jpg(기본 이미지)는 삭제하지 않음)
		for(ProductImageVO img : images) {
			if(!"default.jpg".equals(img.getStoredName())) {
				File file = new File(realPath, img.getStoredName());
				if(file.exists()) file.delete(); // 파일 삭제 실패해도 예외 던지지 않도록 처리
			}
		}
		// 3. DB에서 상품 삭제
		return productDAO.deleteProduct(productId);
	}

	@Override
	public List<String> getAllCategories() {
		return productDAO.getAllCategories();
	}
	@Override
	public List<ProductVO> getProductsByCategory(String category) {
		return productDAO.getProductsByCategory(category);
	}
	@Override
	public ProductVO getProductById(long productId) {
		return productDAO.getProductById(productId);
	}
	@Override
	public int updateProduct(ProductVO vo) {
		return productDAO.updateProduct(vo);
	}
	
	/* 상품관리 - 전체수정 */
	@Transactional
	@Override
	public int updateProductAll(ProductVO vo, List<MultipartFile> newFiles, 
			List<Long> deletedIds, HttpSession session) {
		UserVO loginUser = (UserVO) session.getAttribute("sLoginUser");
		if(loginUser == null) return 0;
		
		int res = 0;
		// 상세 정보 업데이트
		res += productDAO.updateProductAll(vo);
		// 파일 삭제
		if(deletedIds != null && !deletedIds.isEmpty()) {
			String realPath = session.getServletContext().getRealPath("/resources/data/product");
			for(Long imageId : deletedIds) {
				// DB에서 파일명 조회
				ProductImageVO imageDelete = productDAO.getProductImageById(imageId);
				if(imageDelete != null && !"default.jpg".equals(imageDelete.getStoredName())) {
					// 서버 파일 시스템에서 파일 삭제
					File file = new File(realPath, imageDelete.getStoredName());
					if(file.exists()) file.delete(); // 파일 삭제 실패해도 예외 던지지 않도록 처리
				}
				// DB 레코드 삭제
				productDAO.deleteProductImage(imageId);
				res++;
			}
		}
		
		// 새 이미지 파일 등록 처리
		if(newFiles != null && !newFiles.isEmpty()) {
			for(MultipartFile file : newFiles) {
				if(file.isEmpty()) continue;
				
				String realPath = session.getServletContext().getRealPath("/resources/data/product");
				String oFileName = file.getOriginalFilename();
				if(oFileName != null && !oFileName.isEmpty()) {
					String sFileName = oFileName.substring(oFileName.lastIndexOf("."));
					
					String nFileName = UUID.randomUUID().toString() + "_" + loginUser.getIdx() + sFileName;
					File dest = new File(realPath, nFileName);
					try {
						file.transferTo(dest);
					} catch (IOException | IllegalStateException e) {
						e.printStackTrace();
						throw new RuntimeException("파일 전송 실패: " + e.getMessage());
					} 
					ProductImageVO imageVO = new ProductImageVO();
					imageVO.setProductId(vo.getProductId());
					imageVO.setOriginalName(oFileName);
					imageVO.setStoredName(nFileName);
					imageVO.setSize(file.getSize());
					
					productDAO.insertImagesUpdate(imageVO);
					res++;
				}
			}
		}
		return res;
	}
	@Override
	public List<ProductVO> getRelatedProducts(String category, long excludeId) {
		return productDAO.getRelatedProducts(category, excludeId);
	}
}