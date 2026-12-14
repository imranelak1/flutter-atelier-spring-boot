package ma.atelier.gestion.repository;

import ma.atelier.gestion.entity.Commande;
import org.springframework.data.jpa.repository.JpaRepository;

public interface CommandeRepository extends JpaRepository<Commande, Long> {
}
