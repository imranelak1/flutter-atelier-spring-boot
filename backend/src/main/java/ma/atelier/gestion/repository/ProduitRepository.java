package ma.atelier.gestion.repository;

import ma.atelier.gestion.entity.Produit;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ProduitRepository extends JpaRepository<Produit, Long> {
    java.util.List<Produit> findByCategorieId(Long categorieId);
}
