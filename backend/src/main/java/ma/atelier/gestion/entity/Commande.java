package ma.atelier.gestion.entity;

import jakarta.persistence.Entity;
import lombok.Getter;
import lombok.Setter;

@Entity
@Getter @Setter
public class Commande extends Element {
    private java.time.Instant date;

    @jakarta.persistence.ManyToOne(optional = false)
    private Client client;

    @jakarta.persistence.ManyToMany(fetch = jakarta.persistence.FetchType.EAGER)
    private java.util.List<Produit> produits;
}
