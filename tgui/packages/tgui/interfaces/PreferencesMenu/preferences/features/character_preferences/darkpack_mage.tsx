// THIS IS A DARKPACK UI FILE
import { FeatureNumberInput, type FeatureChoiced, type FeatureNumeric } from '../base';
import { FeatureDropdownInput } from '../dropdowns';

export const mage_affiliation: FeatureChoiced = {
  name: 'Affiliation',
  description: 'The Tradition, Technocratic Convention, or other group this Mage belongs to.',
  component: FeatureDropdownInput,
};

export const mage_arete: FeatureNumeric = {
  name: 'Arete',
  description: 'Enlightened will. Caps every Sphere rating.',
  component: FeatureNumberInput,
};
