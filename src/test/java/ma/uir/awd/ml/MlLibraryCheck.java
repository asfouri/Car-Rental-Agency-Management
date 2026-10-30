package ma.uir.awd.ml;

import java.util.ArrayList;

import weka.classifiers.functions.LinearRegression;
import weka.core.Attribute;
import weka.core.DenseInstance;
import weka.core.Instance;
import weka.core.Instances;
import weka.core.SerializationHelper;

/**
 * AWDPU-25 : vérifie que Weka peut entraîner, sauvegarder, recharger et prédire.
 * Exemple fictif : prix total d'une location en fonction du nombre de jours.
 */
public class MlLibraryCheck {

    public static void main(String[] args) throws Exception {

        // 1) Définir la structure des données : une feature (jours) et la cible (prix)
        ArrayList<Attribute> attributs = new ArrayList<>();
        attributs.add(new Attribute("jours"));
        attributs.add(new Attribute("prix"));

        Instances donnees = new Instances("locations", attributs, 0);
        donnees.setClassIndex(1); // la colonne "prix" est ce qu'on veut prédire

        // 2) Données inventées : prix = 300 DH/jour + 50 DH de frais fixes
        for (int jours = 1; jours <= 10; jours++) {
            donnees.add(new DenseInstance(1.0, new double[] { jours, 300 * jours + 50 }));
        }

        // 3) Entraîner un petit modèle
        LinearRegression modele = new LinearRegression();
        modele.buildClassifier(donnees);
        System.out.println("Modèle entraîné :\n" + modele);

        // 4) Sauvegarder le modèle dans un fichier
        String fichier = "model-test.model";
        SerializationHelper.write(fichier, modele);
        System.out.println("Modèle sauvegardé dans " + fichier);

        // 5) Recharger le modèle depuis le fichier
        LinearRegression modeleRecharge = (LinearRegression) SerializationHelper.read(fichier);
        System.out.println("Modèle rechargé.");

        // 6) Faire une prédiction avec le modèle rechargé : location de 7 jours
        Instance nouvelle = new DenseInstance(2);
        nouvelle.setDataset(donnees);
        nouvelle.setValue(0, 7);

        double prediction = modeleRecharge.classifyInstance(nouvelle);
        System.out.printf("Prix prédit pour 7 jours : %.2f DH (attendu : 2150 DH)%n", prediction);
    }
}