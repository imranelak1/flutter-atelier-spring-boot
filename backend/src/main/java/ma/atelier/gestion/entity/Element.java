package ma.atelier.gestion.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;

@MappedSuperclass
@Getter @Setter
public abstract class Element {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
}
